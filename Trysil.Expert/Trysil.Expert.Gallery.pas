(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Gallery;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.Net.URLClient,
  System.Net.HttpClient,
  System.Generics.Collections,
  Vcl.Dialogs,
  ToolsAPI,

  Trysil.Expert.IOTA.Services,
  Trysil.Expert.UI.APIREST;

type

{$IF CompilerVersion >= 37}
  TTGlyph = THandle;
{$ELSE}
  TTGlyph = Cardinal;
{$IFEND}

{ TTTemplate }

  TTTemplate = record
  strict private
    FName: String;
    FDescription: String;
    FFolder: String;
  public
    constructor Create(
      const AName: String;
      const ADescription: String;
      const AFolder: String);

    property Name: String read FName;
    property Description: String read FDescription;
    property Folder: String read FFolder;
  end;

{ TTTemplateWizard }

  TTTemplateWizard = class(
    TNotifierObject,
    IOTAWizard,
    IOTARepositoryWizard,
    IOTARepositoryWizard60,
    IOTARepositoryWizard80,
    IOTAProjectWizard,
    IOTAProjectWizard100)
  strict private
    const ApiRestFolder: String = 'ApiRest';
    const Author: String = 'Trysil';
  strict private
    FTemplate: TTTemplate;
    FCategory: IOTAGalleryCategory;
  public
    constructor Create(
      const ATemplate: TTTemplate;
      const ACategory: IOTAGalleryCategory);

    { IOTAWizard }
    function GetIDString: string;
    function GetName: string;
    function GetState: TWizardState;
    procedure Execute;

    { IOTARepositoryWizard }
    function GetAuthor: string;
    function GetComment: string;
    function GetPage: string;
    function GetGlyph: TTGlyph;

    { IOTARepositoryWizard60 }
    function GetDesigner: string;

    { IOTARepositoryWizard80 }
    function GetGalleryCategory: IOTAGalleryCategory;
    function GetPersonality: string;

    { IOTAProjectWizard100 }
    function IsVisible(AProject: IOTAProject): Boolean;
  end;

{ TTGallery }

  TTGallery = class
  strict private
    const CategoryID: String = 'Trysil.Templates';
    const CategoryName: String = 'Trysil';
    const ManifestUrl: String =
      'https://raw.githubusercontent.com/TTContext/TTemplates/master/' +
      'Templates.json';
    const Timeout: Integer = 2000;
  strict private
    FCategory: IOTAGalleryCategory;
    FWizardIndexes: TList<Integer>;

    function CategoryManager: IOTAGalleryCategoryManager;
    function DownloadManifest: String;
    function ParseTemplates(const AManifest: String): TArray<TTTemplate>;
    function ReadTemplate(const AValue: TJSONValue): TTTemplate;
    procedure AddCategory;
    procedure AddWizard(const ATemplate: TTTemplate);
    procedure RemoveWizards;
    procedure RemoveCategory;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AfterConstruction; override;
    procedure BeforeDestruction; override;
  end;

resourcestring
  STemplateNotAvailable = 'The "%s" template is not available yet.';

implementation

{ TTTemplate }

constructor TTTemplate.Create(
  const AName: String;
  const ADescription: String;
  const AFolder: String);
begin
  FName := AName;
  FDescription := ADescription;
  FFolder := AFolder;
end;

{ TTTemplateWizard }

constructor TTTemplateWizard.Create(
  const ATemplate: TTTemplate;
  const ACategory: IOTAGalleryCategory);
begin
  inherited Create;
  FTemplate := ATemplate;
  FCategory := ACategory;
end;

function TTTemplateWizard.GetIDString: string;
begin
  result := Format('Trysil.Templates.%s', [FTemplate.Folder]);
end;

function TTTemplateWizard.GetName: string;
begin
  result := FTemplate.Name;
end;

function TTTemplateWizard.GetState: TWizardState;
begin
  result := [wsEnabled];
end;

procedure TTTemplateWizard.Execute;
begin
  if FTemplate.Folder.Equals(ApiRestFolder) then
    TTAPIRestForm.ShowDialog
  else
    ShowMessage(Format(STemplateNotAvailable, [FTemplate.Name]));
end;

function TTTemplateWizard.GetAuthor: string;
begin
  result := Author;
end;

function TTTemplateWizard.GetComment: string;
begin
  result := FTemplate.Description;
end;

function TTTemplateWizard.GetPage: string;
begin
  result := FCategory.DisplayName;
end;

function TTTemplateWizard.GetGlyph: TTGlyph;
begin
  result := 0;
end;

function TTTemplateWizard.GetDesigner: string;
begin
  result := dAny;
end;

function TTTemplateWizard.GetGalleryCategory: IOTAGalleryCategory;
begin
  result := FCategory;
end;

function TTTemplateWizard.GetPersonality: string;
begin
  result := sDelphiPersonality;
end;

function TTTemplateWizard.IsVisible(AProject: IOTAProject): Boolean;
begin
  result := True;
end;

{ TTGallery }

constructor TTGallery.Create;
begin
  inherited Create;
  FWizardIndexes := TList<Integer>.Create;
end;

destructor TTGallery.Destroy;
begin
  FWizardIndexes.Free;
  inherited Destroy;
end;

procedure TTGallery.AfterConstruction;
var
  LTemplates: TArray<TTTemplate>;
  LTemplate: TTTemplate;
begin
  inherited AfterConstruction;
  LTemplates := ParseTemplates(DownloadManifest);
  if Length(LTemplates) > 0 then
  begin
    AddCategory;
    for LTemplate in LTemplates do
      AddWizard(LTemplate);
  end;
end;

procedure TTGallery.BeforeDestruction;
begin
  RemoveWizards;
  RemoveCategory;
  inherited BeforeDestruction;
end;

function TTGallery.CategoryManager: IOTAGalleryCategoryManager;
begin
  Supports(BorlandIDEServices, IOTAGalleryCategoryManager, result);
  Assert(Assigned(result));
end;

function TTGallery.DownloadManifest: String;
var
  LClient: THTTPClient;
  LResponse: IHTTPResponse;
begin
  result := String.Empty;
  LClient := THTTPClient.Create;
  try
    LClient.ConnectionTimeout := Timeout;
    LClient.ResponseTimeout := Timeout;
    try
      LResponse := LClient.Get(ManifestUrl);
      if LResponse.StatusCode = 200 then
        result := LResponse.ContentAsString(TEncoding.UTF8);
    except
      on ENetException do
        result := String.Empty;
    end;
  finally
    LClient.Free;
  end;
end;

function TTGallery.ParseTemplates(
  const AManifest: String): TArray<TTTemplate>;
var
  LValue: TJSONValue;
  LTemplates: TJSONArray;
  LIndex: Integer;
begin
  result := [];
  LValue := TJSONObject.ParseJSONValue(AManifest);
  if Assigned(LValue) then
    try
      if LValue.TryGetValue<TJSONArray>('templates', LTemplates) then
      begin
        SetLength(result, LTemplates.Count);
        for LIndex := 0 to LTemplates.Count - 1 do
          result[LIndex] := ReadTemplate(LTemplates.Items[LIndex]);
      end;
    finally
      LValue.Free;
    end;
end;

function TTGallery.ReadTemplate(const AValue: TJSONValue): TTTemplate;
begin
  result := TTTemplate.Create(
    AValue.GetValue<String>('name', String.Empty),
    AValue.GetValue<String>('description', String.Empty),
    AValue.GetValue<String>('folder', String.Empty));
end;

procedure TTGallery.AddCategory;
var
  LManager: IOTAGalleryCategoryManager;
begin
  LManager := CategoryManager;
  FCategory := LManager.AddCategory(
    LManager.FindCategory(sCategoryDelphiNew), CategoryID, CategoryName);
end;

procedure TTGallery.AddWizard(const ATemplate: TTTemplate);
var
  LWizard: IOTAWizard;
begin
  LWizard := TTTemplateWizard.Create(ATemplate, FCategory);
  FWizardIndexes.Add(TTIOTAServices.WizardServices.AddWizard(LWizard));
end;

procedure TTGallery.RemoveWizards;
var
  LIndex: Integer;
begin
  for LIndex in FWizardIndexes do
    TTIOTAServices.WizardServices.RemoveWizard(LIndex);
  FWizardIndexes.Clear;
end;

procedure TTGallery.RemoveCategory;
begin
  if Assigned(FCategory) then
  begin
    CategoryManager.DeleteCategory(FCategory);
    FCategory := nil;
  end;
end;

end.
