(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Template.Connection;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.RegularExpressions,
  System.Generics.Collections,

  Trysil.Expert.Template.Source,
  Trysil.Expert.Template.Parameters;

type

{ TTTemplateConnection }

  TTTemplateConnection = class
  strict private
    const FileNameFormat = '%s.Connection.pas';
    const TemplateDriverUnit = 'Trysil.Data.FireDAC.SQLite';
    const ConstantPattern =
      '^(\s*const\s+(\w+)\s*:\s*\w+\s*=\s*).*;\s*$';
  strict private
    FParameters: TTTemplateParameters;
    FValues: TDictionary<String, String>;
    FConstant: TRegEx;

    function FileName: String;
    function ProcessLine(const ALine: String): String;
  public
    constructor Create(const AParameters: TTTemplateParameters);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure Apply;
  end;

implementation

{ TTTemplateConnection }

constructor TTTemplateConnection.Create(
  const AParameters: TTTemplateParameters);
begin
  inherited Create;
  FParameters := AParameters;
  FValues := TDictionary<String, String>.Create;
end;

destructor TTTemplateConnection.Destroy;
begin
  FValues.Free;
  inherited Destroy;
end;

procedure TTTemplateConnection.AfterConstruction;
var
  LDatabase: TTTemplateDatabase;
begin
  inherited AfterConstruction;
  LDatabase := FParameters.Database;
  FValues.Add('Driver', QuotedStr(LDatabase.Driver));
  FValues.Add('Server', QuotedStr(LDatabase.Host));
  FValues.Add('Port', LDatabase.Port.ToString);
  FValues.Add('Username', QuotedStr(LDatabase.Username));
  FValues.Add('Password', QuotedStr(LDatabase.Password));
  FValues.Add('DatabaseName', QuotedStr(LDatabase.DatabaseName));
  FConstant := TRegEx.Create(ConstantPattern);
end;

function TTTemplateConnection.FileName: String;
begin
  result := TPath.Combine(
    FParameters.Directory,
    Format(FileNameFormat, [FParameters.SourceName]));
end;

function TTTemplateConnection.ProcessLine(const ALine: String): String;
var
  LMatch: TMatch;
  LValue: String;
begin
  result := ALine.Replace(
    TemplateDriverUnit, FParameters.Database.DriverUnit, []);
  LMatch := FConstant.Match(result);
  if LMatch.Success and
    FValues.TryGetValue(LMatch.Groups[2].Value, LValue) then
    result := Format('%s%s;', [LMatch.Groups[1].Value, LValue]);
end;

procedure TTTemplateConnection.Apply;
var
  LFile: TTTemplateTextFile;
  LIndex: Integer;
begin
  if TFile.Exists(FileName) then
  begin
    LFile := TTTemplateTextFile.Create(FileName);
    try
      for LIndex := 0 to LFile.Lines.Count - 1 do
        LFile.Lines[LIndex] := ProcessLine(LFile.Lines[LIndex]);
      LFile.Save;
    finally
      LFile.Free;
    end;
  end;
end;

end.
