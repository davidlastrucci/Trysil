(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Template.Parameters;

interface

uses
  System.SysUtils,
  System.Classes,

  Trysil.Expert.Template.Source;

type

{ TTTemplateDatabase }

  TTTemplateDatabase = class
  strict private
    const Drivers: array[0..6] of String = (
      'FB', 'IB', 'MariaDB', 'Ora', 'PG', 'MSSQL', 'SQLite');
    const DriverUnits: array[0..6] of String = (
      'Trysil.Data.FireDAC.FirebirdSQL',
      'Trysil.Data.FireDAC.InterBase',
      'Trysil.Data.FireDAC.MariaDB',
      'Trysil.Data.FireDAC.Oracle',
      'Trysil.Data.FireDAC.PostgreSQL',
      'Trysil.Data.FireDAC.SqlServer',
      'Trysil.Data.FireDAC.SQLite');
  strict private
    FDriverIndex: Integer;
    FHost: String;
    FPort: Integer;
    FUsername: String;
    FPassword: String;
    FDatabaseName: String;

    function IsValidDriver: Boolean;
    function GetDriver: String;
    function GetDriverUnit: String;
  public
    function Features: TTTemplateFeatures;

    property DriverIndex: Integer read FDriverIndex write FDriverIndex;
    property Driver: String read GetDriver;
    property DriverUnit: String read GetDriverUnit;
    property Host: String read FHost write FHost;
    property Port: Integer read FPort write FPort;
    property Username: String read FUsername write FUsername;
    property Password: String read FPassword write FPassword;
    property DatabaseName: String read FDatabaseName write FDatabaseName;
  end;

{ TTTemplateParameters }

  TTTemplateParameters = class
  strict private
    const SourceNameFormat = 'T%sTemplate';
  strict private
    FFolder: String;
    FDirectory: String;
    FProjectName: String;
    FDatabase: TTTemplateDatabase;

    function GetSourceName: String;
  public
    constructor Create(const AFolder: String);
    destructor Destroy; override;

    property Folder: String read FFolder;
    property SourceName: String read GetSourceName;
    property Directory: String read FDirectory write FDirectory;
    property ProjectName: String read FProjectName write FProjectName;
    property Database: TTTemplateDatabase read FDatabase;
  end;

implementation

{ TTTemplateDatabase }

function TTTemplateDatabase.IsValidDriver: Boolean;
begin
  result :=
    (FDriverIndex >= Low(Drivers)) and (FDriverIndex <= High(Drivers));
end;

function TTTemplateDatabase.GetDriver: String;
begin
  if IsValidDriver then
    result := Drivers[FDriverIndex]
  else
    result := String.Empty;
end;

function TTTemplateDatabase.GetDriverUnit: String;
begin
  if IsValidDriver then
    result := DriverUnits[FDriverIndex]
  else
    result := String.Empty;
end;

function TTTemplateDatabase.Features: TTTemplateFeatures;
var
  LDriver: String;
  LKnown: TArray<String>;
begin
  LKnown := [];
  for LDriver in Drivers do
    LKnown := LKnown + [LDriver.ToLower];
  result := TTTemplateFeatures.Create(LKnown, [GetDriver.ToLower]);
end;

{ TTTemplateParameters }

constructor TTTemplateParameters.Create(const AFolder: String);
begin
  inherited Create;
  FFolder := AFolder;
  FDatabase := TTTemplateDatabase.Create;
end;

destructor TTTemplateParameters.Destroy;
begin
  FDatabase.Free;
  inherited Destroy;
end;

function TTTemplateParameters.GetSourceName: String;
begin
  result := Format(SourceNameFormat, [FFolder]);
end;

end.
