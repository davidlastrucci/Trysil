(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.UI.Design;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Actions,
  System.ImageList,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.Buttons,
  Vcl.ActnList,
  Vcl.ImgList,
  Vcl.VirtualImageList,
  Vcl.Imaging.PngImage,
  Vcl.AppEvnts,

  Trysil.Expert.Consts,
  Trysil.Expert.Project,
  Trysil.Expert.Config,
  Trysil.Expert.Model,
  Trysil.Expert.UI.Themed,
  Trysil.Expert.UI.Images,
  Trysil.Expert.UI.Classes,
  Trysil.Expert.UI.DesignEntity,
  Trysil.Expert.UI.DesignIndexes,
  Trysil.Expert.UI.DesignColumn,
  Trysil.Expert.UI.DesignColumn.DataTypeColumn,
  Trysil.Expert.UI.DesignColumn.EntityTypeColumn,
  Trysil.Expert.UI.DesignColumn.EntityListTypeColumn;

type

{ TTDesignForm }

  TTDesignForm = class(TTThemedForm)
    ActionList: TActionList;
    AddNewEntityAction: TAction;
    EditEntityAction: TAction;
    DeleteEntityAction: TAction;
    AddNewPropertyAction: TAction;
    EditPropertyAction: TAction;
    DeletePropertyAction: TAction;
    MovePropertyUpAction: TAction;
    MovePropertyDownAction: TAction;
    IndexesAction: TAction;
    TreeViewPanel: TPanel;
    TreeViewTitlePanel: TPanel;
    TreeViewToolBarPanel: TPanel;
    AddNewEntityButton: TSpeedButton;
    EditEntityButton: TSpeedButton;
    DeleteEntityButton: TSpeedButton;
    TreeView: TTreeView;
    ListViewPanel: TPanel;
    ListViewTitlePanel: TPanel;
    ListViewToolBarPanel: TPanel;
    AddNewPropertyButton: TSpeedButton;
    EditPropertyButton: TSpeedButton;
    DeletePropertyButton: TSpeedButton;
    MovePropertyUpButton: TSpeedButton;
    MovePropertyDownButton: TSpeedButton;
    IndexesButton: TSpeedButton;
    ListView: TListView;
    SaveButton: TButton;
    CancelButton: TButton;
    procedure ActionListUpdate(Action: TBasicAction; var Handled: Boolean);
    procedure FormShow(Sender: TObject);
    procedure TreeViewCreateNodeClass(
      Sender: TCustomTreeView; var NodeClass: TTreeNodeClass);
    procedure ListViewCreateItemClass(
      Sender: TCustomListView; var ItemClass: TListItemClass);
    procedure AddNewEntity(Sender: TObject);
    procedure EditEntity(Sender: TObject);
    procedure DeleteEntity(Sender: TObject);
    procedure AddNewProperty(Sender: TObject);
    procedure EditProperty(Sender: TObject);
    procedure DeleteProperty(Sender: TObject);
    procedure MovePropertyUp(Sender: TObject);
    procedure MovePropertyDown(Sender: TObject);
    procedure ShowIndexes(Sender: TObject);
    procedure TreeViewChange(Sender: TObject; Node: TTreeNode);
    procedure SaveButtonClick(Sender: TObject);
  strict private
    const Margin: Integer = 40;
    const ActionImagesSize: Integer = 20;
  strict private
    FDirectory: String;
    FEntities: TTEntities;

    procedure SetImages;
    procedure SetButtonImages(const AImages: TCustomImageList);
    procedure RelinkButton(
      const AButton: TSpeedButton; const AImages: TCustomImageList);
    function SelectedEntity: TTEntity;
    function SelectedColumn: TTAbstractColumn;
    procedure SelectColumn(const AColumn: TTAbstractColumn);
    procedure UpdateMoveActions;
    function CanDeleteColumn(
      const AEntity: TTEntity; const AColumn: TTAbstractColumn): Boolean;

    procedure ShowEntities;
    procedure ShowColumns;
  strict protected
    function HelpPage: String; override;
  public
    constructor Create(const ADirectory: String); reintroduce;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    class procedure ShowDialog(const AProject: TTProject);
  end;

implementation

{$R *.dfm}

{ TTDesignForm }

constructor TTDesignForm.Create(const ADirectory: String);
begin
  inherited Create(nil);
  FDirectory := ADirectory;
  FEntities := TTEntities.Create;
end;

destructor TTDesignForm.Destroy;
begin
  FEntities.Free;
  inherited Destroy;
end;

procedure TTDesignForm.AfterConstruction;
begin
  inherited AfterConstruction;
  SetImages;
  FEntities.LoadFromDirectory(FDirectory);
end;

procedure TTDesignForm.SetImages;
var
  LItemImages: TVirtualImageList;
  LActionImages: TVirtualImageList;
begin
  LItemImages := TTImagesDataModule.Instance.CreateItemImages(Self);
  TreeView.Images := LItemImages;
  ListView.SmallImages := LItemImages;

  LActionImages := TTImagesDataModule.Instance.CreateImageList(
    Self, ActionImagesSize, [
      TTIcon.Add, TTIcon.Edit, TTIcon.Delete,
      TTIcon.Add, TTIcon.Edit, TTIcon.Delete,
      TTIcon.Up, TTIcon.Down, TTIcon.Indexes]);
  ActionList.Images := LActionImages;
  SetButtonImages(LActionImages);
end;

procedure TTDesignForm.SetButtonImages(const AImages: TCustomImageList);
var
  LButtons: TArray<TSpeedButton>;
  LButton: TSpeedButton;
begin
  LButtons := [
    AddNewEntityButton, EditEntityButton, DeleteEntityButton,
    AddNewPropertyButton, EditPropertyButton, DeletePropertyButton,
    MovePropertyUpButton, MovePropertyDownButton, IndexesButton];
  for LButton in LButtons do
    RelinkButton(LButton, AImages);
end;

procedure TTDesignForm.RelinkButton(
  const AButton: TSpeedButton; const AImages: TCustomImageList);
var
  LAction: TBasicAction;
begin
  LAction := AButton.Action;
{$IF CompilerVersion >= 35}
  if LAction is TCustomAction then
    TCustomAction(LAction).ImageName :=
      AImages.GetNameByIndex(TCustomAction(LAction).ImageIndex);
  AButton.Images := AImages;
{$ENDIF}
  AButton.Action := nil;
  AButton.Action := LAction;
end;

procedure TTDesignForm.ActionListUpdate(
  Action: TBasicAction; var Handled: Boolean);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
  LEnabled: Boolean;
begin
  LNode := TreeView.Selected;
  EditEntityAction.Enabled :=
    Assigned(LNode) and (not LEntityNode.ReadOnly);
  DeleteEntityAction.Enabled := EditEntityAction.Enabled;

  AddNewPropertyAction.Enabled := EditEntityAction.Enabled;
  IndexesAction.Enabled := EditEntityAction.Enabled;

  LItem := ListView.Selected;
  LEnabled := EditEntityAction.Enabled and Assigned(LItem) and
    ((not (LColumnItem.Value is TTColumn)) or
    (not (TTColumn(LColumnItem.Value).DataType in [dtPrimaryKey, dtVersion])));
  EditPropertyAction.Enabled := LEnabled;
  DeletePropertyAction.Enabled := LEnabled;
  UpdateMoveActions;

  Handled := True;
end;

function TTDesignForm.SelectedEntity: TTEntity;
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  result := nil;
  LNode := TreeView.Selected;
  if Assigned(LNode) then
    result := LEntityNode.Value;
end;

function TTDesignForm.SelectedColumn: TTAbstractColumn;
var
  LEntity: TTEntity;
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
begin
  result := nil;
  LEntity := SelectedEntity;
  LItem := ListView.Selected;
  if Assigned(LEntity) and Assigned(LItem) then
    result := LColumnItem.Value;
end;

procedure TTDesignForm.SelectColumn(const AColumn: TTAbstractColumn);
var
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
begin
  for LItem in ListView.Items do
    if LColumnItem.Value = AColumn then
    begin
      ListView.Selected := LItem;
      ListView.ItemFocused := LItem;
      LItem.MakeVisible(False);
    end;
end;

procedure TTDesignForm.UpdateMoveActions;
var
  LColumn: TTAbstractColumn;
begin
  LColumn := SelectedColumn;
  MovePropertyUpAction.Enabled :=
    EditEntityAction.Enabled and Assigned(LColumn) and
    SelectedEntity.Columns.CanMoveUp(LColumn);
  MovePropertyDownAction.Enabled :=
    EditEntityAction.Enabled and Assigned(LColumn) and
    SelectedEntity.Columns.CanMoveDown(LColumn);
end;

procedure TTDesignForm.MovePropertyUp(Sender: TObject);
var
  LColumn: TTAbstractColumn;
begin
  LColumn := SelectedColumn;
  if Assigned(LColumn) then
  begin
    SelectedEntity.Columns.MoveUp(LColumn);
    ShowColumns;
    SelectColumn(LColumn);
  end;
end;

procedure TTDesignForm.MovePropertyDown(Sender: TObject);
var
  LColumn: TTAbstractColumn;
begin
  LColumn := SelectedColumn;
  if Assigned(LColumn) then
  begin
    SelectedEntity.Columns.MoveDown(LColumn);
    ShowColumns;
    SelectColumn(LColumn);
  end;
end;

procedure TTDesignForm.ShowIndexes(Sender: TObject);
var
  LEntity: TTEntity;
begin
  LEntity := SelectedEntity;
  if IndexesAction.Enabled and Assigned(LEntity) then
    TTDesignIndexesForm.ShowDialog(FEntities, LEntity);
end;

procedure TTDesignForm.ShowEntities;
var
  LEntity: TTEntity;
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  TreeView.Items.BeginUpdate;
  try
    for LEntity in FEntities.Entities do
    begin
      LNode := TreeView.Items.AddChild(nil, LEntity.Name);
      LEntityNode.Value := LEntity;
    end;
  finally
    TreeView.Items.EndUpdate;
  end;
end;

procedure TTDesignForm.ShowColumns;
var
  LColumn: TTAbstractColumn;
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
begin
  ListView.Items.BeginUpdate;
  try
    ListView.Items.Clear;
    LNode := TreeView.Selected;
    if Assigned(LNode) then
      for LColumn in LEntityNode.Value.Columns.Columns do
      begin
        LItem := ListView.Items.Add;
        LColumnItem.Value := LColumn;
    end;
  finally
    ListView.Items.EndUpdate;
  end;
end;

procedure TTDesignForm.FormShow(Sender: TObject);
begin
  ShowEntities;
end;

procedure TTDesignForm.TreeViewCreateNodeClass(
  Sender: TCustomTreeView; var NodeClass: TTreeNodeClass);
begin
  NodeClass := TTEntityTreeNode;
end;

procedure TTDesignForm.ListViewCreateItemClass(
  Sender: TCustomListView; var ItemClass: TListItemClass);
begin
  ItemClass := TTColumnListItem;
end;

procedure TTDesignForm.AddNewEntity(Sender: TObject);
var
  FAdded: Boolean;
  LEntity: TTEntity;
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  FAdded := False;
  LEntity := TTEntity.Create(FEntities);
  try
    if TTDesignEntityForm.ShowDialog(FEntities, LEntity) then
    begin
      LNode := TreeView.Items.AddChild(nil, LEntity.Name);
      LEntityNode.Value := LEntity;
      FEntities.AddEntity(LEntity);
      FAdded := True;

      TreeView.Items.AlphaSort(False);
      TreeView.Selected := LNode;
    end;
  finally
    if not FAdded then
      LEntity.Free;
  end;
end;

procedure TTDesignForm.EditEntity(Sender: TObject);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  if EditEntityButton.Enabled then
  begin
    LNode := TreeView.Selected;
    if Assigned(LNode) then
      if TTDesignEntityForm.ShowDialog(FEntities, LEntityNode.Value) then
      begin
        LNode.Text := LEntityNode.Value.Name;
        TreeView.Items.AlphaSort(False);
        TreeView.Selected := LNode;
      end;
  end;
end;

procedure TTDesignForm.DeleteEntity(Sender: TObject);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  LNode := TreeView.Selected;
  if Assigned(LNode) then
    if MessageDlg(
      Format(SDeleteEntity, [LNode.Text]),
      TMsgDlgType.mtConfirmation,
      [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
      0,
      TMsgDlgBtn.mbNo) = mrYes then
    begin
      FEntities.DeleteEntity(LEntityNode.Value);
      ListView.Items.Clear;
      TreeView.Items.Delete(LNode);
    end;
end;

procedure TTDesignForm.AddNewProperty(Sender: TObject);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
begin
  LNode := TreeView.Selected;
  if Assigned(LNode) then
    if TTDesignColumnForm.ShowDialog(FEntities, LEntityNode.Value) then
      ShowColumns;
end;

procedure TTDesignForm.EditProperty(Sender: TObject);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
  LEntity: TTEntity;
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
  LColumn: TTAbstractColumn;
  LResult: Boolean;
begin
  if EditPropertyAction.Enabled then
  begin
    LNode := TreeView.Selected;
    if Assigned(LNode) then
    begin
      LEntity := LEntityNode.Value;
      LItem := ListView.Selected;
      if Assigned(LItem) then
      begin
        LColumn := LColumnItem.Value;
        if LColumn is TTColumn then
          LResult := TTDesignDataTypeColumnForm.ShowDialog(
            LEntity, TTColumn(LColumn))
        else if LColumn is TTLazyColumn then
          LResult := TTDesignEntityTypeColumnForm.ShowDialog(
            FEntities, LEntity, TTLazyColumn(LColumn))
        else if LColumn is TTLazyListColumn then
          LResult := TTDesignEntityListTypeColumnForm.ShowDialog(
            FEntities, LEntity, TTLazyListColumn(LColumn))
        else
          LResult := False;

        if LResult then
          ShowColumns;
      end;
    end;
  end;
end;

procedure TTDesignForm.DeleteProperty(Sender: TObject);
var
  LNode: TTreeNode;
  LEntityNode: TTEntityTreeNode absolute LNode;
  LEntity: TTEntity;
  LItem: TListItem;
  LColumnItem: TTColumnListItem absolute LItem;
  LColumn: TTAbstractColumn;
begin
  LNode := TreeView.Selected;
  if Assigned(LNode) then
  begin
    LEntity := LEntityNode.Value;
    LItem := ListView.Selected;
    if Assigned(LItem) then
    begin
      LColumn := LColumnItem.Value;
      if CanDeleteColumn(LEntity, LColumn) and (MessageDlg(
        Format(SDeleteColumn, [LItem.Caption]),
        TMsgDlgType.mtConfirmation,
        [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
        0,
        TMsgDlgBtn.mbNo) = mrYes) then
      begin
        LEntity.Columns.DeleteColumn(LColumn);
        ListView.Items.Delete(LItem.Index);
      end;
    end;
  end;
end;

function TTDesignForm.CanDeleteColumn(
  const AEntity: TTEntity; const AColumn: TTAbstractColumn): Boolean;
var
  LIndex: TTUniqueIndex;
begin
  LIndex := AEntity.UniqueIndexes.FindIndexUsing(AColumn);
  result := not Assigned(LIndex);
  if not result then
    MessageDlg(
      Format(SColumnInUniqueIndex, [
        AColumn.Name, LIndex.IndexName(AEntity.TableName)]),
      TMsgDlgType.mtError,
      [TMsgDlgBtn.mbOK],
      0);
end;

procedure TTDesignForm.TreeViewChange(Sender: TObject; Node: TTreeNode);
begin
  ShowColumns;
end;

procedure TTDesignForm.SaveButtonClick(Sender: TObject);
begin
  FEntities.SaveToDirectory(FDirectory);
  ModalResult := mrOk;
end;

function TTDesignForm.HelpPage: String;
begin
  result := 'design/';
end;

class procedure TTDesignForm.ShowDialog(const AProject: TTProject);
var
  LDialog: TTDesignForm;
begin
  LDialog := TTDesignForm.Create(TTUtils.TrysilFolder(AProject.Directory));
  try
    LDialog.ShowModal;
  finally
    LDialog.Free;
  end;
end;

end.
