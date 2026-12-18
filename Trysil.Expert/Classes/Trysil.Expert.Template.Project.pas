(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Template.Project;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.RegularExpressions,
  System.Generics.Collections,

  Trysil.Expert.Template.Source;

type

{ TTTemplateProject }

  TTTemplateProject = class
  strict private
    FDirectory: String;
    FSourceName: String;
    FProjectName: String;
    FFeatures: TTTemplateFeatures;
    FReplacements: TList<TPair<String, String>>;

    function Files(const AExtensions: array of String): TArray<String>;
    function ProjectFile(const AExtension: String): String;
    function FormName(const AMatch: TMatch): String;
    function DprUnits: TArray<TPair<String, String>>;
    function IsUnitReference(const ALine: String): Boolean;
    function IsBlockStart(const ALine: String): Boolean;
    function IsBlockEnd(const ALine: String): Boolean;
    function FormType(const AUnit: String): String;
    procedure WriteReference(
      const ALines: TStrings;
      const AIndent: String;
      const AUnit: TPair<String, String>);
    procedure WriteReferences(const ALines: TStrings; const AIndent: String);
    procedure ReplaceReferences(
      const ASource: TArray<String>; const ALines: TStrings);
    function RenameLine(const ALine: String): String;
    procedure RenameText(const AFileName: String);
    procedure RenameFile(const AFileName: String);
  public
    constructor Create(
      const ADirectory: String;
      const ASourceName: String;
      const AProjectName: String;
      const AFeatures: TTTemplateFeatures);
    destructor Destroy; override;

    procedure AddReplacement(const AFrom: String; const ATo: String);
    procedure ProcessSources;
    procedure SyncProject;
    procedure Rename;
    procedure NewProjectGuid;
    procedure RemoveEmptyFolders;
  end;

implementation

{ TTTemplateProject }

constructor TTTemplateProject.Create(
  const ADirectory: String;
  const ASourceName: String;
  const AProjectName: String;
  const AFeatures: TTTemplateFeatures);
begin
  inherited Create;
  FDirectory := ADirectory;
  FSourceName := ASourceName;
  FProjectName := AProjectName;
  FFeatures := AFeatures;
  FReplacements := TList<TPair<String, String>>.Create;
end;

destructor TTTemplateProject.Destroy;
begin
  FReplacements.Free;
  inherited Destroy;
end;

procedure TTTemplateProject.AddReplacement(
  const AFrom: String; const ATo: String);
begin
  FReplacements.Add(TPair<String, String>.Create(AFrom, ATo));
end;

function TTTemplateProject.Files(
  const AExtensions: array of String): TArray<String>;
var
  LFileName: String;
  LExtension: String;
begin
  result := [];
  for LFileName in TDirectory.GetFiles(
    FDirectory, '*', TSearchOption.soAllDirectories) do
    for LExtension in AExtensions do
      if SameText(TPath.GetExtension(LFileName), LExtension) then
        result := result + [LFileName];
end;

function TTTemplateProject.ProjectFile(const AExtension: String): String;
begin
  result := TPath.Combine(
    FDirectory, Format('%s%s', [FSourceName, AExtension]));
end;

procedure TTTemplateProject.ProcessSources;
var
  LSource: TTTemplateSource;
  LFileName: String;
begin
  LSource := TTTemplateSource.Create(FFeatures);
  try
    for LFileName in Files(['.pas', '.dpr', '.dfm', '.fmx', '.sql']) do
      if not LSource.Process(LFileName) then
        TFile.Delete(LFileName);
  finally
    LSource.Free;
  end;
end;

function TTTemplateProject.FormName(const AMatch: TMatch): String;
begin
  result := '';
  if AMatch.Groups.Count > 2 then
    result := AMatch.Groups[2].Value;
end;

function TTTemplateProject.DprUnits: TArray<TPair<String, String>>;
var
  LMatch: TMatch;
begin
  result := [];
  for LMatch in TRegEx.Matches(
    TFile.ReadAllText(ProjectFile('.dpr')),
    '\bin\s+''([^'']+)''(?:\s*\{\s*(\w+)[^}]*\})?') do
    result := result + [TPair<String, String>.Create(
      LMatch.Groups[1].Value, FormName(LMatch))];
end;

function TTTemplateProject.IsUnitReference(const ALine: String): Boolean;
begin
  result := TRegEx.IsMatch(
    ALine, '^\s*<DCCReference Include="[^"]+\.pas"/?>\s*$');
end;

function TTTemplateProject.IsBlockStart(const ALine: String): Boolean;
begin
  result := TRegEx.IsMatch(
    ALine, '^\s*<DCCReference Include="[^"]+\.pas">\s*$');
end;

function TTTemplateProject.IsBlockEnd(const ALine: String): Boolean;
begin
  result := TRegEx.IsMatch(ALine, '^\s*</DCCReference>\s*$');
end;

function TTTemplateProject.FormType(const AUnit: String): String;
begin
  result := 'dfm';
  if TFile.Exists(TPath.Combine(
    FDirectory, TPath.ChangeExtension(AUnit, '.fmx'))) then
    result := 'fmx';
end;

procedure TTTemplateProject.WriteReference(
  const ALines: TStrings;
  const AIndent: String;
  const AUnit: TPair<String, String>);
begin
  if AUnit.Value.IsEmpty then
    ALines.Add(Format('%s<DCCReference Include="%s"/>', [AIndent, AUnit.Key]))
  else
  begin
    ALines.Add(Format('%s<DCCReference Include="%s">', [AIndent, AUnit.Key]));
    ALines.Add(Format('%s    <Form>%s</Form>', [AIndent, AUnit.Value]));
    ALines.Add(Format('%s    <FormType>%s</FormType>', [
      AIndent, FormType(AUnit.Key)]));
    ALines.Add(Format('%s</DCCReference>', [AIndent]));
  end;
end;

procedure TTTemplateProject.WriteReferences(
  const ALines: TStrings; const AIndent: String);
var
  LUnit: TPair<String, String>;
begin
  for LUnit in DprUnits do
    WriteReference(ALines, AIndent, LUnit);
end;

procedure TTTemplateProject.ReplaceReferences(
  const ASource: TArray<String>; const ALines: TStrings);
var
  LLine: String;
  LWritten: Boolean;
  LSkipping: Boolean;
begin
  LWritten := False;
  LSkipping := False;
  for LLine in ASource do
    if LSkipping then
      LSkipping := not IsBlockEnd(LLine)
    else if not IsUnitReference(LLine) then
      ALines.Add(LLine)
    else
    begin
      LSkipping := IsBlockStart(LLine);
      if not LWritten then
      begin
        WriteReferences(ALines, LLine.Substring(0, LLine.IndexOf('<')));
        LWritten := True;
      end;
    end;
end;

procedure TTTemplateProject.SyncProject;
var
  LFile: TTTemplateTextFile;
  LSource: TArray<String>;
begin
  LFile := TTTemplateTextFile.Create(ProjectFile('.dproj'));
  try
    LSource := LFile.Lines.ToStringArray;
    LFile.Lines.Clear;
    ReplaceReferences(LSource, LFile.Lines);
    LFile.Save;
  finally
    LFile.Free;
  end;
end;

function TTTemplateProject.RenameLine(const ALine: String): String;
var
  LReplacement: TPair<String, String>;
begin
  result := ALine;
  for LReplacement in FReplacements do
    result := result.Replace(
      LReplacement.Key, LReplacement.Value, [rfReplaceAll]);
  result := result.Replace(FSourceName, FProjectName, [rfReplaceAll]);
end;

procedure TTTemplateProject.RenameText(const AFileName: String);
var
  LFile: TTTemplateTextFile;
  LIndex: Integer;
begin
  LFile := TTTemplateTextFile.Create(AFileName);
  try
    for LIndex := 0 to LFile.Lines.Count - 1 do
      LFile.Lines[LIndex] := RenameLine(LFile.Lines[LIndex]);
    LFile.Save;
  finally
    LFile.Free;
  end;
end;

procedure TTTemplateProject.RenameFile(const AFileName: String);
var
  LName: String;
begin
  LName := TPath.GetFileName(AFileName);
  if LName.Contains(FSourceName) then
    TFile.Move(
      AFileName,
      TPath.Combine(
        TPath.GetDirectoryName(AFileName),
        LName.Replace(
          FSourceName, FProjectName, [rfReplaceAll])));
end;

procedure TTTemplateProject.Rename;
var
  LFileName: String;
begin
  for LFileName in Files(
    ['.pas', '.dpr', '.dproj', '.dfm', '.fmx', '.json', '.sql']) do
    RenameText(LFileName);

  for LFileName in TDirectory.GetFiles(
    FDirectory, '*', TSearchOption.soAllDirectories) do
    RenameFile(LFileName);
end;

procedure TTTemplateProject.NewProjectGuid;
var
  LFile: TTTemplateTextFile;
  LIndex: Integer;
begin
  LFile := TTTemplateTextFile.Create(TPath.Combine(
    FDirectory, Format('%s.dproj', [FProjectName])));
  try
    for LIndex := 0 to LFile.Lines.Count - 1 do
      LFile.Lines[LIndex] := TRegEx.Replace(
        LFile.Lines[LIndex],
        '<ProjectGuid>[^<]*</ProjectGuid>',
        Format('<ProjectGuid>%s</ProjectGuid>', [TGUID.NewGuid.ToString]));
    LFile.Save;
  finally
    LFile.Free;
  end;
end;

procedure TTTemplateProject.RemoveEmptyFolders;
var
  LFolders: TArray<String>;
  LIndex: Integer;
begin
  LFolders := TDirectory.GetDirectories(
    FDirectory, '*', TSearchOption.soAllDirectories);
  for LIndex := High(LFolders) downto Low(LFolders) do
    if TDirectory.IsEmpty(LFolders[LIndex]) then
      TDirectory.Delete(LFolders[LIndex]);
end;

end.
