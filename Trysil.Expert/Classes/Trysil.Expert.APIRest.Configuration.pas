(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.APIRest.Configuration;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.JSon,

  Trysil.Expert.Classes,
  Trysil.Expert.Consts,
  Trysil.Expert.APIRest.Parameters,
  Trysil.Expert.Template.Parameters,
  Trysil.Expert.Template.Rules;

type

{ TTApiRestConfiguration }

  TTApiRestConfiguration = class
  strict private
    const PrivateKeyFile = 'keys\private.pem';
    const PublicKeyFile = 'keys\public.pem';
  strict private
    FParameters: TTApiRestParameters;

    function ConfigFolder: String;
    procedure SetDatabase(
      const AObject: TJSonObject; const ADatabase: TTTemplateDatabase);
    procedure SetSecrets(const AFile: TTTemplateJSonFile);
    procedure ConfigureMain;
    function RenameTenant: String;
    procedure ConfigureTenant;
    procedure ConfigureSettings;
  public
    constructor Create(const AParameters: TTApiRestParameters);

    procedure Apply;
  end;

implementation

{ TTApiRestConfiguration }

constructor TTApiRestConfiguration.Create(
  const AParameters: TTApiRestParameters);
begin
  inherited Create;
  FParameters := AParameters;
end;

function TTApiRestConfiguration.ConfigFolder: String;
begin
  result := TPath.Combine(FParameters.Directory, '_Config');
end;

procedure TTApiRestConfiguration.SetDatabase(
  const AObject: TJSonObject; const ADatabase: TTTemplateDatabase);
begin
  TTTemplateJSonFile.SetText(AObject, 'driver', ADatabase.Driver);
  TTTemplateJSonFile.SetText(AObject, 'server', ADatabase.Host);
  TTTemplateJSonFile.SetNumber(AObject, 'port', ADatabase.Port);
  TTTemplateJSonFile.SetText(AObject, 'username', ADatabase.Username);
  TTTemplateJSonFile.SetText(AObject, 'password', ADatabase.Password);
  TTTemplateJSonFile.SetText(
    AObject, 'databaseName', ADatabase.DatabaseName);
end;

procedure TTApiRestConfiguration.SetSecrets(const AFile: TTTemplateJSonFile);
var
  LKeys: TJSonArray;
  LKey: TJSonObject;
begin
  TTTemplateJSonFile.SetText(
    AFile.Find('secrets'), 'password', FParameters.PasswordSecret);
  if FParameters.Has(TTApiRestFeature.RS256) then
    TTTemplateJSonFile.SetText(
      AFile.Find('secrets.jwtKeys'), 'signingKey', PrivateKeyFile);

  LKey := nil;
  if Assigned(AFile.Find('secrets.jwtKeys')) then
  begin
    LKeys := AFile.Find('secrets.jwtKeys').GetValue('keys') as TJSonArray;
    if Assigned(LKeys) and (LKeys.Count > 0) then
      LKey := LKeys.Items[0] as TJSonObject;
  end;

  if FParameters.Has(TTApiRestFeature.RS256) then
    TTTemplateJSonFile.SetText(LKey, 'publicKey', PublicKeyFile)
  else
    TTTemplateJSonFile.SetText(LKey, 'secret', FParameters.JWTSecret);
end;

procedure TTApiRestConfiguration.ConfigureMain;
var
  LFile: TTTemplateJSonFile;
begin
  LFile := TTTemplateJSonFile.Create(TPath.Combine(
    ConfigFolder, Format('%s.json', [FParameters.ProjectName])));
  try
    TTTemplateJSonFile.SetText(
      LFile.Find('server'), 'baseUri', FParameters.BaseUri);
    TTTemplateJSonFile.SetNumber(
      LFile.Find('server'), 'port', FParameters.Port);
    SetDatabase(LFile.Find('database'), FParameters.Database);
    SetDatabase(LFile.Find('log.database'), FParameters.LogDatabase);
    if FParameters.Has(TTApiRestFeature.Auth) then
      SetSecrets(LFile);
    LFile.Save;
  finally
    LFile.Free;
  end;
end;

function TTApiRestConfiguration.RenameTenant: String;
var
  LFolders: TArray<String>;
begin
  LFolders := TDirectory.GetDirectories(
    TPath.Combine(ConfigFolder, 'Tenants'));
  if Length(LFolders) <> 1 then
    raise ETExpertException.Create(STenantFolderNotValid);

  result := TPath.Combine(
    TPath.Combine(ConfigFolder, 'Tenants'),
    Format('localhost-%d', [FParameters.Port]));
  if not SameText(LFolders[0], result) then
    TDirectory.Move(LFolders[0], result);
end;

procedure TTApiRestConfiguration.ConfigureTenant;
var
  LFile: TTTemplateJSonFile;
begin
  LFile := TTTemplateJSonFile.Create(
    TPath.Combine(RenameTenant, '_config.json'));
  try
    SetDatabase(LFile.Find('database'), FParameters.Database);
    SetDatabase(LFile.Find('log.database'), FParameters.LogDatabase);
    LFile.Save;
  finally
    LFile.Free;
  end;
end;

procedure TTApiRestConfiguration.ConfigureSettings;
var
  LFileName: String;
  LFile: TTTemplateJSonFile;
begin
  LFileName := TPath.Combine(
    FParameters.Directory, '__trysil\__settings\settings.json');
  if TFile.Exists(LFileName) then
  begin
    LFile := TTTemplateJSonFile.Create(LFileName);
    try
      TTTemplateJSonFile.SetNumber(
        LFile.Root, 'databaseType', FParameters.Database.DriverIndex);
      LFile.Save;
    finally
      LFile.Free;
    end;
  end;
end;

procedure TTApiRestConfiguration.Apply;
begin
  ConfigureMain;
  if FParameters.Has(TTApiRestFeature.MultiTenant) then
    ConfigureTenant;
  ConfigureSettings;
end;

end.
