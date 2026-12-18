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
  System.NetEncoding,
  System.UITypes,
  System.Net.URLClient,
  System.Net.HttpClient,
  System.Generics.Collections,
  Winapi.Windows,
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
    FIcon: String;
    FPages: TArray<String>;
  public
    constructor Create(
      const AName: String;
      const ADescription: String;
      const AFolder: String;
      const AIcon: String;
      const APages: TArray<String>);

    property Name: String read FName;
    property Description: String read FDescription;
    property Folder: String read FFolder;
    property Icon: String read FIcon;
    property Pages: TArray<String> read FPages;
  end;

{ TTIconFile }

  TTIconFile = class
  strict private
    const CountOffset: Integer = 4;
    const EntriesOffset: Integer = 6;
    const EntryLength: Integer = 16;
    const EntrySizeOffset: Integer = 8;
    const EntryDataOffset: Integer = 12;
    const MaxWidth: Integer = 256;
    const IconVersion: Cardinal = $00030000;
  strict private
    FBytes: TBytes;

    procedure CheckRange(const AOffset: Int64; const ALength: Int64);
    function ReadUInt16(const AOffset: Integer): Word;
    function ReadUInt32(const AOffset: Integer): Cardinal;
    function EntryStart(const AIndex: Integer): Integer;
    function EntryWidth(const AIndex: Integer): Integer;
    function LargestEntry: Integer;
  public
    constructor Create(const ABytes: TBytes);

    function CreateLargestIcon: HICON;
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
    const Author: String = 'Trysil';
    const TrysilVariable: String = 'Trysil';
{$IF CompilerVersion >= 37}
    const LibFolder: String = 'Lib\370';
{$ELSEIF CompilerVersion >= 36}
    const LibFolder: String = 'Lib\290';
{$ELSEIF CompilerVersion >= 35}
    const LibFolder: String = 'Lib\280';
{$ELSEIF CompilerVersion >= 34}
    const LibFolder: String = 'Lib\270';
{$ELSE}
    const LibFolder: String = 'Lib\260';
{$IFEND}
  strict private
    FTemplate: TTTemplate;
    FCategory: IOTAGalleryCategory;
    FIcon: HICON;

    procedure LoadIcon;
    procedure ReleaseIcon;
    function CanCreateProject: Boolean;
    function Confirm(const AMessage: String): Boolean;
    procedure CreateProject;
  public
    constructor Create(
      const ATemplate: TTTemplate;
      const ACategory: IOTAGalleryCategory);
    destructor Destroy; override;

    procedure AfterConstruction; override;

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
    function ReadPages(const AValue: TJSONValue): TArray<String>;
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
  SInvalidIconFile = 'Invalid icon file.';
  STrysilVariableMissing =
    'The Trysil environment variable is missing.'#13#10#13#10 +
    'Without it the new project does not compile.'#13#10#13#10 +
    'Set it to the %s folder of Trysil in Tools > Options > ' +
    'Environment Variables, then restart the IDE.'#13#10#13#10 +
    'Create the project anyway?';
  STrysilFolderMissing =
    'The Trysil environment variable points to a folder that does not ' +
    'exist:'#13#10'%s'#13#10#13#10 +
    'Until it is fixed the new project does not compile.'#13#10#13#10 +
    'Set it to the %s folder of Trysil in Tools > Options > ' +
    'Environment Variables, then restart the IDE.'#13#10#13#10 +
    'Create the project anyway?';

implementation

{ TTTemplate }

constructor TTTemplate.Create(
  const AName: String;
  const ADescription: String;
  const AFolder: String;
  const AIcon: String;
  const APages: TArray<String>);
begin
  FName := AName;
  FDescription := ADescription;
  FFolder := AFolder;
  FIcon := AIcon;
  FPages := APages;
end;

{ TTIconFile }

constructor TTIconFile.Create(const ABytes: TBytes);
begin
  inherited Create;
  FBytes := ABytes;
end;

procedure TTIconFile.CheckRange(const AOffset: Int64; const ALength: Int64);
begin
  if (AOffset < 0) or (ALength <= 0) or
    (AOffset + ALength > Length(FBytes)) then
    raise EReadError.Create(SInvalidIconFile);
end;

function TTIconFile.ReadUInt16(const AOffset: Integer): Word;
begin
  CheckRange(AOffset, SizeOf(Word));
  Move(FBytes[AOffset], result, SizeOf(Word));
end;

function TTIconFile.ReadUInt32(const AOffset: Integer): Cardinal;
begin
  CheckRange(AOffset, SizeOf(Cardinal));
  Move(FBytes[AOffset], result, SizeOf(Cardinal));
end;

function TTIconFile.EntryStart(const AIndex: Integer): Integer;
begin
  result := EntriesOffset + (AIndex * EntryLength);
end;

function TTIconFile.EntryWidth(const AIndex: Integer): Integer;
begin
  CheckRange(EntryStart(AIndex), EntryLength);
  result := FBytes[EntryStart(AIndex)];
  if result = 0 then
    result := MaxWidth;
end;

function TTIconFile.LargestEntry: Integer;
var
  LIndex: Integer;
begin
  result := 0;
  for LIndex := 1 to ReadUInt16(CountOffset) - 1 do
    if EntryWidth(LIndex) > EntryWidth(result) then
      result := LIndex;
end;

function TTIconFile.CreateLargestIcon: HICON;
var
  LStart: Integer;
  LSize: Cardinal;
  LOffset: Cardinal;
begin
  LStart := EntryStart(LargestEntry);
  LSize := ReadUInt32(LStart + EntrySizeOffset);
  LOffset := ReadUInt32(LStart + EntryDataOffset);
  CheckRange(LOffset, LSize);
  result := CreateIconFromResourceEx(
    @FBytes[LOffset], LSize, True, IconVersion, 0, 0, LR_DEFAULTCOLOR);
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

destructor TTTemplateWizard.Destroy;
begin
  ReleaseIcon;
  inherited Destroy;
end;

procedure TTTemplateWizard.AfterConstruction;
begin
  inherited AfterConstruction;
  if not FTemplate.Icon.IsEmpty then
    try
      LoadIcon;
    except
      on Exception do
        ReleaseIcon;
    end;
end;

procedure TTTemplateWizard.LoadIcon;
var
  LIconFile: TTIconFile;
begin
  LIconFile := TTIconFile.Create(
    TNetEncoding.Base64.DecodeStringToBytes(FTemplate.Icon));
  try
    FIcon := LIconFile.CreateLargestIcon;
  finally
    LIconFile.Free;
  end;
end;

procedure TTTemplateWizard.ReleaseIcon;
begin
  if FIcon <> 0 then
  begin
    DestroyIcon(FIcon);
    FIcon := 0;
  end;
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
  if CanCreateProject then
    CreateProject;
end;

function TTTemplateWizard.CanCreateProject: Boolean;
var
  LFolder: String;
begin
  LFolder := GetEnvironmentVariable(TrysilVariable);
  if LFolder.IsEmpty then
    result := Confirm(Format(STrysilVariableMissing, [LibFolder]))
  else if not DirectoryExists(LFolder) then
    result := Confirm(Format(STrysilFolderMissing, [LFolder, LibFolder]))
  else
    result := True;
end;

function TTTemplateWizard.Confirm(const AMessage: String): Boolean;
begin
  result := MessageDlg(
    AMessage, TMsgDlgType.mtWarning, mbYesNo, 0) = mrYes;
end;

procedure TTTemplateWizard.CreateProject;
begin
  TTAPIRestForm.ShowDialog(
    FTemplate.Name, FTemplate.Folder, FTemplate.Pages);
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
  result := FIcon;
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
    AValue.GetValue<String>('folder', String.Empty),
    AValue.GetValue<String>('icon', String.Empty),
    ReadPages(AValue));
end;

function TTGallery.ReadPages(const AValue: TJSONValue): TArray<String>;
var
  LPages: TJSONArray;
  LPage: TJSONValue;
begin
  result := [];
  if AValue.TryGetValue<TJSONArray>('pages', LPages) then
    for LPage in LPages do
      result := result + [LPage.Value];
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
