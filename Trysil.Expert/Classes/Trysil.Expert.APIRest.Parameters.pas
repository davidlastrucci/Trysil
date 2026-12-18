(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.APIRest.Parameters;

interface

uses
  System.SysUtils,
  System.Classes,

  Trysil.Expert.Template.Source,
  Trysil.Expert.Template.Parameters;

{$SCOPEDENUMS ON}

type

{ TTApiRestFeature }

  TTApiRestFeature = (MultiTenant, Auth, Log, RS256, Sqids, OpenApi);

{ TTApiRestFeatures }

  TTApiRestFeatures = set of TTApiRestFeature;

{ TTApiRestParameters }

  TTApiRestParameters = class
  strict private
    const FeatureNames: array[TTApiRestFeature] of String = (
      'multitenant', 'auth', 'log', 'rs256', 'sqids', 'openapi');
  strict private
    FDirectory: String;
    FProjectName: String;
    FServiceName: String;
    FDescription: String;
    FFeatures: TTApiRestFeatures;
    FBaseUri: String;
    FPort: Integer;
    FDatabase: TTTemplateDatabase;
    FLogDatabase: TTTemplateDatabase;
    FJWTSecret: String;
    FPasswordSecret: String;

    class function NewSecret: String;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    function Has(const AFeature: TTApiRestFeature): Boolean;
    function TemplateFeatures: TTTemplateFeatures;

    property Directory: String read FDirectory write FDirectory;
    property ProjectName: String read FProjectName write FProjectName;
    property ServiceName: String read FServiceName write FServiceName;
    property Description: String read FDescription write FDescription;
    property Features: TTApiRestFeatures read FFeatures write FFeatures;
    property BaseUri: String read FBaseUri write FBaseUri;
    property Port: Integer read FPort write FPort;
    property Database: TTTemplateDatabase read FDatabase;
    property LogDatabase: TTTemplateDatabase read FLogDatabase;
    property JWTSecret: String read FJWTSecret;
    property PasswordSecret: String read FPasswordSecret;
  end;

implementation

{ TTApiRestParameters }

constructor TTApiRestParameters.Create;
begin
  inherited Create;
  FDatabase := TTTemplateDatabase.Create;
  FLogDatabase := TTTemplateDatabase.Create;
end;

destructor TTApiRestParameters.Destroy;
begin
  FLogDatabase.Free;
  FDatabase.Free;
  inherited Destroy;
end;

procedure TTApiRestParameters.AfterConstruction;
begin
  inherited AfterConstruction;
  FJWTSecret := NewSecret;
  FPasswordSecret := NewSecret;
end;

class function TTApiRestParameters.NewSecret: String;
var
  LIndex: Integer;
begin
  result := String.Empty;
  for LIndex := 1 to 2 do
    result := Format('%s%s', [
      result,
      TGUID.NewGuid.ToString
        .Replace('{', '', [rfReplaceAll])
        .Replace('}', '', [rfReplaceAll])
        .Replace('-', '', [rfReplaceAll])
        .ToLower]);
end;

function TTApiRestParameters.Has(const AFeature: TTApiRestFeature): Boolean;
begin
  result := AFeature in FFeatures;
end;

function TTApiRestParameters.TemplateFeatures: TTTemplateFeatures;
var
  LFeature: TTApiRestFeature;
  LKnown: TArray<String>;
  LActive: TArray<String>;
begin
  LKnown := [];
  LActive := [];
  for LFeature := Low(TTApiRestFeature) to High(TTApiRestFeature) do
  begin
    LKnown := LKnown + [FeatureNames[LFeature]];
    if LFeature in FFeatures then
      LActive := LActive + [FeatureNames[LFeature]];
  end;
  result := TTTemplateFeatures.Create(LKnown, LActive);
end;

end.
