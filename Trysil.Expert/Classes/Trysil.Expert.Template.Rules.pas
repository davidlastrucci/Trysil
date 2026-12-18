(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Template.Rules;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.JSon,

  Trysil.Expert.Classes,
  Trysil.Expert.Consts,
  Trysil.Expert.Template.Source;

type

{ TTTemplateJSonFile }

  TTTemplateJSonFile = class
  strict private
    FFileName: String;
    FRoot: TJSonObject;
  public
    constructor Create(const AFileName: String);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure Save;

    function Find(const APath: String): TJSonObject;

    class procedure SetText(
      const AObject: TJSonObject;
      const AName: String;
      const AValue: String); static;
    class procedure SetNumber(
      const AObject: TJSonObject;
      const AName: String;
      const AValue: Integer); static;

    property Root: TJSonObject read FRoot;
  end;

{ TTTemplateRules }

  TTTemplateRules = class
  strict private
    FDirectory: String;
    FFeatures: TTTemplateFeatures;

    function Keep(const AConditions: TJSonArray): Boolean;
    function FullPath(const APath: String): String;
    procedure RemovePath(const APath: String);
    procedure RemoveMember(const AFileName: String; const AMember: String);
    procedure RemoveFromObject(
      const AValue: TJSonValue;
      const AParts: TArray<String>;
      const AIndex: Integer);
    procedure RemoveFromArray(
      const AValue: TJSonValue;
      const AParts: TArray<String>;
      const AIndex: Integer);
    procedure Remove(const AKey: String);
    procedure ApplyRules(const ARules: String);
  public
    constructor Create(
      const ADirectory: String; const AFeatures: TTTemplateFeatures);

    procedure Apply(const ARules: String);
  end;

implementation

{ TTTemplateJSonFile }

constructor TTTemplateJSonFile.Create(const AFileName: String);
begin
  inherited Create;
  FFileName := AFileName;
end;

destructor TTTemplateJSonFile.Destroy;
begin
  if Assigned(FRoot) then
    FRoot.Free;
  inherited Destroy;
end;

procedure TTTemplateJSonFile.AfterConstruction;
var
  LValue: TJSonValue;
begin
  inherited AfterConstruction;
  LValue := TJSonObject.ParseJSONValue(
    TFile.ReadAllText(FFileName, TEncoding.UTF8));
  if not (LValue is TJSonObject) then
  begin
    if Assigned(LValue) then
      LValue.Free;
    raise ETExpertException.CreateFmt(SJSonNotValid, [FFileName]);
  end;
  FRoot := TJSonObject(LValue);
end;

procedure TTTemplateJSonFile.Save;
begin
  TFile.WriteAllBytes(FFileName, TEncoding.UTF8.GetBytes(FRoot.Format(2)));
end;

function TTTemplateJSonFile.Find(const APath: String): TJSonObject;
var
  LName: String;
  LValue: TJSonValue;
begin
  result := FRoot;
  for LName in APath.Split(['.']) do
    if Assigned(result) then
    begin
      LValue := result.GetValue(LName);
      if LValue is TJSonObject then
        result := TJSonObject(LValue)
      else
        result := nil;
    end;
end;

class procedure TTTemplateJSonFile.SetText(
  const AObject: TJSonObject; const AName: String; const AValue: String);
begin
  if Assigned(AObject) then
  begin
    AObject.RemovePair(AName).Free;
    AObject.AddPair(AName, AValue);
  end;
end;

class procedure TTTemplateJSonFile.SetNumber(
  const AObject: TJSonObject; const AName: String; const AValue: Integer);
begin
  if Assigned(AObject) then
  begin
    AObject.RemovePair(AName).Free;
    AObject.AddPair(AName, TJSonNumber.Create(AValue));
  end;
end;

{ TTTemplateRules }

constructor TTTemplateRules.Create(
  const ADirectory: String; const AFeatures: TTTemplateFeatures);
begin
  inherited Create;
  FDirectory := ADirectory;
  FFeatures := AFeatures;
end;

function TTTemplateRules.Keep(const AConditions: TJSonArray): Boolean;
var
  LCondition: TJSonValue;
begin
  result := True;
  for LCondition in AConditions do
    result := result and FFeatures.Holds(LCondition.Value);
end;

function TTTemplateRules.FullPath(const APath: String): String;
begin
  result := TPath.Combine(
    FDirectory,
    APath.TrimRight(['/']).Replace('/', PathDelim, [rfReplaceAll]));
end;

procedure TTTemplateRules.RemovePath(const APath: String);
begin
  if APath.EndsWith('/') then
  begin
    if TDirectory.Exists(FullPath(APath)) then
      TDirectory.Delete(FullPath(APath), True);
  end
  else if TFile.Exists(FullPath(APath)) then
    TFile.Delete(FullPath(APath));
end;

procedure TTTemplateRules.RemoveFromArray(
  const AValue: TJSonValue;
  const AParts: TArray<String>;
  const AIndex: Integer);
var
  LItem: TJSonValue;
begin
  if (AValue is TJSonArray) and (AIndex <= High(AParts)) then
    for LItem in TJSonArray(AValue) do
      RemoveFromObject(LItem, AParts, AIndex);
end;

procedure TTTemplateRules.RemoveFromObject(
  const AValue: TJSonValue;
  const AParts: TArray<String>;
  const AIndex: Integer);
var
  LObject: TJSonObject;
  LName: String;
begin
  if AValue is TJSonObject then
  begin
    LObject := TJSonObject(AValue);
    LName := AParts[AIndex];
    if LName.EndsWith('[]') then
      RemoveFromArray(
        LObject.GetValue(LName.Substring(0, LName.Length - 2)),
        AParts,
        AIndex + 1)
    else if AIndex = High(AParts) then
      LObject.RemovePair(LName).Free
    else
      RemoveFromObject(LObject.GetValue(LName), AParts, AIndex + 1);
  end;
end;

procedure TTTemplateRules.RemoveMember(
  const AFileName: String; const AMember: String);
var
  LFile: TTTemplateJSonFile;
begin
  if TFile.Exists(FullPath(AFileName)) then
  begin
    LFile := TTTemplateJSonFile.Create(FullPath(AFileName));
    try
      RemoveFromObject(LFile.Root, AMember.Split(['.']), 0);
      LFile.Save;
    finally
      LFile.Free;
    end;
  end;
end;

procedure TTTemplateRules.Remove(const AKey: String);
var
  LIndex: Integer;
begin
  LIndex := AKey.IndexOf('#');
  if LIndex < 0 then
    RemovePath(AKey)
  else
    RemoveMember(AKey.Substring(0, LIndex), AKey.Substring(LIndex + 1));
end;

procedure TTTemplateRules.Apply(const ARules: String);
begin
  if not ARules.IsEmpty then
    ApplyRules(ARules);
end;

procedure TTTemplateRules.ApplyRules(const ARules: String);
var
  LValue: TJSonValue;
  LPair: TJSonPair;
begin
  LValue := TJSonObject.ParseJSONValue(ARules);
  if not (LValue is TJSonObject) then
  begin
    if Assigned(LValue) then
      LValue.Free;
    raise ETExpertException.Create(SRulesNotValid);
  end;
  try
    for LPair in TJSonObject(LValue) do
      if not Keep(LPair.JsonValue as TJSonArray) then
        Remove(LPair.JsonString.Value);
  finally
    LValue.Free;
  end;
end;

end.
