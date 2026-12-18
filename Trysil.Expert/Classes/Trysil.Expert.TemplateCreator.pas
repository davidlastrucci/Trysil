(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.TemplateCreator;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,

  Trysil.Expert.Classes,
  Trysil.Expert.Consts,
  Trysil.Expert.IOTA,
  Trysil.Expert.Template.Parameters,
  Trysil.Expert.Template.Archive,
  Trysil.Expert.Template.Rules,
  Trysil.Expert.Template.Project,
  Trysil.Expert.Template.Connection;

type

{ TTTemplateCreator }

  TTTemplateCreator = class
  strict private
    FParameters: TTTemplateParameters;

    function ProjectFile(const AExtension: String): String;
    procedure CheckDirectory;
    procedure CheckTemplate;
    procedure ApplyRules(const ATemplate: TTTemplateArchive);
    procedure Configure;
    procedure Generate(const ATemplate: TTTemplateArchive);
  public
    constructor Create(const AParameters: TTTemplateParameters);

    procedure CreateProject;
    procedure OpenProject;
  end;

implementation

{ TTTemplateCreator }

constructor TTTemplateCreator.Create(const AParameters: TTTemplateParameters);
begin
  inherited Create;
  FParameters := AParameters;
end;

function TTTemplateCreator.ProjectFile(const AExtension: String): String;
begin
  result := TPath.Combine(
    FParameters.Directory,
    Format('%s%s', [FParameters.SourceName, AExtension]));
end;

procedure TTTemplateCreator.CheckDirectory;
begin
  if TDirectory.Exists(FParameters.Directory) and
    (not TDirectory.IsEmpty(FParameters.Directory)) then
    raise ETExpertException.CreateFmt(
      STargetNotEmpty, [FParameters.Directory]);
  TDirectory.CreateDirectory(FParameters.Directory);
end;

procedure TTTemplateCreator.CheckTemplate;
begin
  if not TFile.Exists(ProjectFile('.dpr')) then
  begin
    if TDirectory.IsEmpty(FParameters.Directory) then
      TDirectory.Delete(FParameters.Directory);
    raise ETExpertException.CreateFmt(
      STemplateNotAvailable, [FParameters.Folder]);
  end;
end;

procedure TTTemplateCreator.ApplyRules(const ATemplate: TTTemplateArchive);
var
  LRules: TTTemplateRules;
begin
  LRules := TTTemplateRules.Create(
    FParameters.Directory, FParameters.Database.Features);
  try
    LRules.Apply(ATemplate.Rules);
  finally
    LRules.Free;
  end;
end;

procedure TTTemplateCreator.Configure;
var
  LConnection: TTTemplateConnection;
begin
  LConnection := TTTemplateConnection.Create(FParameters);
  try
    LConnection.Apply;
  finally
    LConnection.Free;
  end;
end;

procedure TTTemplateCreator.Generate(const ATemplate: TTTemplateArchive);
var
  LProject: TTTemplateProject;
begin
  LProject := TTTemplateProject.Create(
    FParameters.Directory,
    FParameters.SourceName,
    FParameters.ProjectName,
    FParameters.Database.Features);
  try
    LProject.ProcessSources;
    ApplyRules(ATemplate);
    LProject.SyncProject;
    Configure;
    LProject.Rename;
    LProject.NewProjectGuid;
    LProject.RemoveEmptyFolders;
  finally
    LProject.Free;
  end;
end;

procedure TTTemplateCreator.CreateProject;
var
  LTemplate: TTTemplateArchive;
begin
  CheckDirectory;
  LTemplate := TTTemplateArchive.Create(FParameters.Folder);
  try
    LTemplate.Download;
    LTemplate.ExtractTo(FParameters.Directory);
    CheckTemplate;
    Generate(LTemplate);
  finally
    LTemplate.Free;
  end;
end;

procedure TTTemplateCreator.OpenProject;
begin
  TTIOTA.OpenProject(
    TPath.Combine(
      FParameters.Directory,
      Format('%s.dproj', [FParameters.ProjectName])));
end;

end.
