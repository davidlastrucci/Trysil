(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.ActionsMenu;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.ImageList,
  System.Actions,
  Winapi.Windows,
  Vcl.Dialogs,
  Vcl.Graphics,
  Vcl.ImgList,
  Vcl.VirtualImageList,
  Vcl.ActnList,
  Vcl.Controls,
  Vcl.Menus,
  ToolsAPI,

  Trysil.Expert.IOTA,
  Trysil.Expert.IOTA.Services,
  Trysil.Expert.Project,
  Trysil.Expert.UI.Design,
  Trysil.Expert.UI.GenerateSQL,
  Trysil.Expert.UI.GenerateModel,
  Trysil.Expert.UI.APIRest,
  Trysil.Expert.UI.InstallSkills,
  Trysil.Expert.UI.Themes,
  Trysil.Expert.UI.Images,
  Trysil.Expert.UI.Settings,
  Trysil.Expert.UI.About;

type

{ TTActionsMenuDatamodule }

  TTActionsMenuDatamodule = class(TDataModule)
    ActionLists: TActionList;
    TTEDesignAction: TAction;
    TTEGenerateSQLAction: TAction;
    TTEGenerateModelAction: TAction;
    TTENewAPIRESTAction: TAction;
    TTEInstallSkillsAction: TAction;
    TTESettingsAction: TAction;
    TTEAboutAction: TAction;
    PopupMenu: TPopupMenu;
    TTEDesignMenuItem: TMenuItem;
    TTESeparator01MenuItem: TMenuItem;
    TTEGenerateSQLMenuItem: TMenuItem;
    TTEGenerateModelMenuItem: TMenuItem;
    TTESeparator02MenuItem: TMenuItem;
    TTEInstallSkillsMenuItem: TMenuItem;
    TTESeparator03MenuItem: TMenuItem;
    TTENewAPIRestMenuItem: TMenuItem;
    TTESeparator04MenuItem: TMenuItem;
    TTESettingsMenuItem: TMenuItem;
    TTESeparator05MenuItem: TMenuItem;
    TTEAboutMenuItem: TMenuItem;
    procedure TTEDesignActionUpdate(Sender: TObject);
    procedure TTEDesignActionExecute(Sender: TObject);
    procedure TTEGenerateSQLActionUpdate(Sender: TObject);
    procedure TTEGenerateSQLActionExecute(Sender: TObject);
    procedure TTEGenerateModelActionUpdate(Sender: TObject);
    procedure TTEGenerateModelActionExecute(Sender: TObject);
    procedure TTEInstallSkillsActionUpdate(Sender: TObject);
    procedure TTEInstallSkillsActionExecute(Sender: TObject);
    procedure TTENewAPIRESTActionUpdate(Sender: TObject);
    procedure TTENewAPIRESTActionExecute(Sender: TObject);
    procedure TTESettingsActionUpdate(Sender: TObject);
    procedure TTESettingsActionExecute(Sender: TObject);
    procedure TTEAboutActionExecute(Sender: TObject);
  strict private
    const JSonFolder: String = '__trysil.model';
    const MenuIcons: array [0..6] of TTIcon = (
      TTIcon.Design,
      TTIcon.DDL,
      TTIcon.Model,
      TTIcon.Skills,
      TTIcon.Api,
      TTIcon.Settings,
      TTIcon.About);
{$IF CompilerVersion < 35}
    const MenuImagesSize: Integer = 16;
{$ENDIF}
  strict private
    FTrysilMenuItem: TMenuItem;
{$IF CompilerVersion < 35}
    FMenuImages: TVirtualImageList;
{$ENDIF}

    procedure AddMenuAndToolbar;

    procedure AddMainMenu(const AServices: INTAServices);
    procedure AddSubMenuItems(const AServices: INTAServices);
    procedure AddSubMenuItem(
      const AServices: INTAServices;
      const AAction: TAction;
      const AMenuItem: TMenuItem);

    procedure AddToolbar(const AServices: INTAServices);
    procedure AddToolbarButtons(const AServices: INTAServices);
    procedure AddToolbarButton(
      const AServices: INTAServices; const AAction: TAction);

    function ActiveTrysilProject: TTProject;
    function MenuActions: TArray<TAction>;
{$IF CompilerVersion >= 35}
    procedure ApplyImage(
      const AServices: INTAServices;
      const AAction: TAction;
      const AIcon: TTIcon;
      const ADark: Boolean);
{$ENDIF}
    procedure ApplyImages(const AServices: INTAServices; const ADark: Boolean);
    procedure ThemeChanged(const AIsDarkTheme: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure AfterConstruction; override;
  end;

resourcestring
  SMenuCaption = 'Trysil';
  SMenuName = 'TrysilMenuItem';
  SToolbarName = 'TrysilToolbar';
  SToolbarTitle = 'Trysil - Delphi ORM';

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

{ TTActionsMenuDatamodule }

constructor TTActionsMenuDatamodule.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTrysilMenuItem := TMenuItem.Create(nil);
{$IF CompilerVersion < 35}
  FMenuImages := nil;
{$ENDIF}
end;

destructor TTActionsMenuDatamodule.Destroy;
begin
  TTThemingServices.Instance.OnThemeChanged := nil;
  FTrysilMenuItem.Free;
  inherited Destroy;
end;

procedure TTActionsMenuDatamodule.AfterConstruction;
begin
  inherited AfterConstruction;
  AddMenuAndToolbar;
end;

procedure TTActionsMenuDatamodule.AddMenuAndToolbar;
var
  LServices: INTAServices;
begin
  LServices := TTIOTAServices.INTAServices;
  AddMainMenu(LServices);
  AddToolbar(LServices);
  ApplyImages(LServices, TTThemingServices.Instance.IsDarkTheme);
  TTThemingServices.Instance.OnThemeChanged := ThemeChanged;
end;

function TTActionsMenuDatamodule.MenuActions: TArray<TAction>;
begin
  result := [
    TTEDesignAction,
    TTEGenerateSQLAction,
    TTEGenerateModelAction,
    TTEInstallSkillsAction,
    TTENewAPIRESTAction,
    TTESettingsAction,
    TTEAboutAction];
end;

{$IF CompilerVersion >= 35}

procedure TTActionsMenuDatamodule.ApplyImage(
  const AServices: INTAServices;
  const AAction: TAction;
  const AIcon: TTIcon;
  const ADark: Boolean);
var
  LImages: TTImagesDataModule;
  LGraphics: TGraphicArray;
begin
  LImages := TTImagesDataModule.Instance;
  LGraphics := LImages.CreateGraphics(AIcon, ADark);
  try
    AAction.ImageIndex := AServices.AddImage(
      LImages.IconName(AIcon, ADark), LGraphics);
  finally
    LImages.FreeGraphics(LGraphics);
  end;
end;

procedure TTActionsMenuDatamodule.ApplyImages(
  const AServices: INTAServices; const ADark: Boolean);
var
  LActions: TArray<TAction>;
  LIndex: Integer;
begin
  LActions := MenuActions;
  for LIndex := Low(LActions) to High(LActions) do
    ApplyImage(AServices, LActions[LIndex], MenuIcons[LIndex], ADark);
end;

{$ELSE}

procedure TTActionsMenuDatamodule.ApplyImages(
  const AServices: INTAServices; const ADark: Boolean);
var
  LActions: TArray<TAction>;
  LBase: Integer;
  LIndex: Integer;
begin
  if Assigned(FMenuImages) then
    FMenuImages.Free;
  FMenuImages := TTImagesDataModule.Instance.CreateImageList(
    Self, MenuImagesSize, ADark, MenuIcons);
  LBase := AServices.AddImages(FMenuImages);
  LActions := MenuActions;
  for LIndex := Low(LActions) to High(LActions) do
    LActions[LIndex].ImageIndex := LBase + LIndex;
end;

{$ENDIF}

procedure TTActionsMenuDatamodule.ThemeChanged(const AIsDarkTheme: Boolean);
begin
  ApplyImages(TTIOTAServices.INTAServices, AIsDarkTheme);
end;

procedure TTActionsMenuDatamodule.AddMainMenu(const AServices: INTAServices);
begin
  FTrysilMenuItem.Caption := SMenuCaption;
  FTrysilMenuItem.Name := SMenuName;
  AServices.AddActionMenu(
    'ProjectMenu', nil, FTrysilMenuItem, False, False);

  AddSubMenuItems(AServices);
end;

procedure TTActionsMenuDatamodule.AddSubMenuItems(const AServices: INTAServices);
begin
  AddSubMenuItem(AServices, TTEDesignAction, TTEDesignMenuItem);
  AddSubMenuItem(AServices, nil, TTESeparator01MenuItem);
  AddSubMenuItem(AServices, TTEGenerateSQLAction, TTEGenerateSQLMenuItem);
  AddSubMenuItem(AServices, TTEGenerateModelAction, TTEGenerateModelMenuItem);
  AddSubMenuItem(AServices, nil, TTESeparator02MenuItem);
  AddSubMenuItem(AServices, TTEInstallSkillsAction, TTEInstallSkillsMenuItem);
  AddSubMenuItem(AServices, nil, TTESeparator03MenuItem);
  AddSubMenuItem(AServices, TTENewAPIRESTAction, TTENewAPIRestMenuItem);
  AddSubMenuItem(AServices, nil, TTESeparator04MenuItem);
  AddSubMenuItem(AServices, TTESettingsAction, TTESettingsMenuItem);
  AddSubMenuItem(AServices, nil, TTESeparator05MenuItem);
  AddSubMenuItem(AServices, TTEAboutAction, TTEAboutMenuItem);
end;

procedure TTActionsMenuDatamodule.AddSubMenuItem(
  const AServices: INTAServices;
  const AAction: TAction;
  const AMenuItem: TMenuItem);
begin
  AServices.AddActionMenu(
    FTrysilMenuItem.Name, AAction, AMenuItem, True, True);
end;

procedure TTActionsMenuDatamodule.AddToolbar(const AServices: INTAServices);
begin
  AServices.NewToolbar(SToolbarName, SToolbarTitle);
  AddToolbarButtons(AServices);
end;

procedure TTActionsMenuDatamodule.AddToolbarButtons(
  const AServices: INTAServices);
begin
  AddToolbarButton(AServices, TTEDesignAction);
  AddToolbarButton(AServices, TTEGenerateSQLAction);
  AddToolbarButton(AServices, TTEGenerateModelAction);
  AddToolbarButton(AServices, TTEInstallSkillsAction);
  AddToolbarButton(AServices, TTENewAPIRESTAction);
  AddToolbarButton(AServices, TTESettingsAction);
  AddToolbarButton(AServices, TTEAboutAction);
end;

procedure TTActionsMenuDatamodule.AddToolbarButton(
  const AServices: INTAServices;
  const AAction: TAction);
begin
  AServices.AddToolButton(
    SToolbarName,
    Format('%sButton', [AAction.Name]),
    AAction,
    False);
end;

function TTActionsMenuDatamodule.ActiveTrysilProject: TTProject;
var
  LProject: IOTAProject;
begin
  LProject := TTIOTA.ActiveProject;
  if Assigned(LProject) then
    result := TTProject.Create(LProject.FileName);
end;

procedure TTActionsMenuDatamodule.TTEDesignActionUpdate(Sender: TObject);
begin
  TTEDesignAction.Enabled := TTIOTA.IsActiveProject;
end;

procedure TTActionsMenuDatamodule.TTEDesignActionExecute(Sender: TObject);
begin
  if TTIOTA.IsActiveProject then
    TTDesignForm.ShowDialog(ActiveTrysilProject);
end;

procedure TTActionsMenuDatamodule.TTEGenerateSQLActionUpdate(Sender: TObject);
begin
  TTEGenerateSQLAction.Enabled := TTIOTA.IsActiveProject;
end;

procedure TTActionsMenuDatamodule.TTEGenerateSQLActionExecute(Sender: TObject);
begin
  if TTIOTA.IsActiveProject then
    TTGenerateSQL.ShowDialog(ActiveTrysilProject);
end;

procedure TTActionsMenuDatamodule.TTEGenerateModelActionUpdate(Sender: TObject);
begin
  TTEGenerateModelAction.Enabled := TTIOTA.IsActiveProject;
end;

procedure TTActionsMenuDatamodule.TTEGenerateModelActionExecute(Sender: TObject);
begin
  if TTIOTA.IsActiveProject then
    TTGenerateModel.ShowDialog(ActiveTrysilProject);
end;

procedure TTActionsMenuDatamodule.TTEInstallSkillsActionUpdate(Sender: TObject);
begin
  TTEInstallSkillsAction.Enabled := TTIOTA.IsActiveProject;
end;

procedure TTActionsMenuDatamodule.TTEInstallSkillsActionExecute(
  Sender: TObject);
begin
  if TTIOTA.IsActiveProject then
    TTInstallSkillsForm.ShowDialog(ActiveTrysilProject);
end;

procedure TTActionsMenuDatamodule.TTENewAPIRESTActionUpdate(Sender: TObject);
var
  LProject: IOTAProject;
begin
  LProject := TTIOTA.ActiveProject;
  TTENewAPIRESTAction.Enabled := not Assigned(LProject);
end;

procedure TTActionsMenuDatamodule.TTENewAPIRESTActionExecute(Sender: TObject);
begin
  TTAPIRestForm.ShowDialog;
end;

procedure TTActionsMenuDatamodule.TTESettingsActionUpdate(Sender: TObject);
begin
  TTESettingsAction.Enabled := TTIOTA.IsActiveProject;
end;

procedure TTActionsMenuDatamodule.TTESettingsActionExecute(Sender: TObject);
begin
  if TTIOTA.IsActiveProject then
    TTSettingsForm.ShowDialog;
end;

procedure TTActionsMenuDatamodule.TTEAboutActionExecute(Sender: TObject);
begin
  TTAboutForm.ShowDialog;
end;

end.
