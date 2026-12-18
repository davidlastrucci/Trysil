(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.APIRestCreator;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,

  Trysil.Expert.Classes,
  Trysil.Expert.Consts,
  Trysil.Expert.IOTA,
  Trysil.Expert.APIRest.Parameters,
  Trysil.Expert.APIRest.Configuration,
  Trysil.Expert.Template.Archive,
  Trysil.Expert.Template.Rules,
  Trysil.Expert.Template.Project;

type

{ TTAPIRestCreator }

  TTAPIRestCreator = class
  strict private
    const TemplateFolder = 'ApiRest';
    const SourceProject = 'TApiRestTemplate';
    const SourceService = 'ApiRestTemplateService';
    const SourceDescription = 'TApiRestTemplate - API REST';
  strict private
    FParameters: TTApiRestParameters;

    procedure CheckDirectory;
    procedure ApplyRules(const ATemplate: TTTemplateArchive);
    procedure Generate(const ATemplate: TTTemplateArchive);
    procedure Configure;
  public
    constructor Create(const AParameters: TTApiRestParameters);

    procedure CreateProject;
    procedure OpenProject;
  end;

implementation

{ TTAPIRestCreator }

constructor TTAPIRestCreator.Create(const AParameters: TTApiRestParameters);
begin
  inherited Create;
  FParameters := AParameters;
end;

procedure TTAPIRestCreator.CheckDirectory;
begin
  if TDirectory.Exists(FParameters.Directory) and
    (not TDirectory.IsEmpty(FParameters.Directory)) then
    raise ETExpertException.CreateFmt(
      STargetNotEmpty, [FParameters.Directory]);
  TDirectory.CreateDirectory(FParameters.Directory);
end;

procedure TTAPIRestCreator.ApplyRules(const ATemplate: TTTemplateArchive);
var
  LRules: TTTemplateRules;
begin
  LRules := TTTemplateRules.Create(
    FParameters.Directory, FParameters.TemplateFeatures);
  try
    LRules.Apply(ATemplate.Rules);
  finally
    LRules.Free;
  end;
end;

procedure TTAPIRestCreator.Generate(const ATemplate: TTTemplateArchive);
var
  LProject: TTTemplateProject;
begin
  LProject := TTTemplateProject.Create(
    FParameters.Directory,
    SourceProject,
    FParameters.ProjectName,
    FParameters.TemplateFeatures);
  try
    LProject.AddReplacement(SourceDescription, FParameters.Description);
    LProject.AddReplacement(SourceService, FParameters.ServiceName);
    LProject.ProcessSources;
    ApplyRules(ATemplate);
    LProject.SyncProject;
    LProject.Rename;
    LProject.NewProjectGuid;
    LProject.RemoveEmptyFolders;
  finally
    LProject.Free;
  end;
end;

procedure TTAPIRestCreator.Configure;
var
  LConfiguration: TTApiRestConfiguration;
begin
  LConfiguration := TTApiRestConfiguration.Create(FParameters);
  try
    LConfiguration.Apply;
  finally
    LConfiguration.Free;
  end;
end;

procedure TTAPIRestCreator.CreateProject;
var
  LTemplate: TTTemplateArchive;
begin
  CheckDirectory;
  LTemplate := TTTemplateArchive.Create(TemplateFolder);
  try
    LTemplate.Download;
    LTemplate.ExtractTo(FParameters.Directory);
    Generate(LTemplate);
  finally
    LTemplate.Free;
  end;
  Configure;
end;

procedure TTAPIRestCreator.OpenProject;
begin
  TTIOTA.OpenProject(
    TPath.Combine(
      FParameters.Directory,
      Format('%s.dproj', [FParameters.ProjectName])));
end;

end.
