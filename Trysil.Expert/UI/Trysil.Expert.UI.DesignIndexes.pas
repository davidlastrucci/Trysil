(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.UI.DesignIndexes;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.CheckLst,

  Trysil.Expert.Consts,
  Trysil.Expert.Validator,
  Trysil.Expert.Model,
  Trysil.Expert.SQLCreator,
  Trysil.Expert.UI.Themes,
  Trysil.Expert.UI.Themed;

type

{ TTDesignIndexesForm }

  TTDesignIndexesForm = class(TTThemedForm)
    IndexesPanel: TPanel;
    IndexesTitlePanel: TPanel;
    IndexesToolBarPanel: TPanel;
    AddIndexButton: TButton;
    DeleteIndexButton: TButton;
    IndexesListView: TListView;
    ColumnsPanel: TPanel;
    ColumnsTitlePanel: TPanel;
    ColumnsToolBarPanel: TPanel;
    MoveColumnUpButton: TButton;
    MoveColumnDownButton: TButton;
    UniqueCheckBox: TCheckBox;
    ColumnsCheckListBox: TCheckListBox;
    SaveButton: TButton;
    CancelButton: TButton;
    procedure AddIndexButtonClick(Sender: TObject);
    procedure DeleteIndexButtonClick(Sender: TObject);
    procedure IndexesListViewSelectItem(
      Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure IndexesListViewCustomDrawItem(
      Sender: TCustomListView;
      Item: TListItem;
      State: TCustomDrawState;
      var DefaultDraw: Boolean);
    procedure ColumnsCheckListBoxClick(Sender: TObject);
    procedure ColumnsCheckListBoxClickCheck(Sender: TObject);
    procedure MoveColumnUpButtonClick(Sender: TObject);
    procedure MoveColumnDownButtonClick(Sender: TObject);
    procedure UniqueCheckBoxClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
  strict private
    FEntities: TTEntities;
    FEntity: TTEntity;
    FIndexes: TObjectList<TTEntityIndex>;
    FAutomaticIndexes: TList<TTIndex>;
    FValidator: TTValidator;

    procedure CopyIndexes;
    procedure CopyIndex(const ASource: TTEntityIndex);
    procedure CollectAutomaticIndexes;
    function IsEligible(
      const AColumn: TTAbstractColumn; const AUnique: Boolean): Boolean;
    function IsCovered(const AIndex: TTIndex): Boolean;
    procedure DrawCovered(const ACanvas: TCanvas; const AItem: TListItem);
    function SelectedIndex: TTEntityIndex;
    function SelectedColumn: TTAbstractColumn;
    procedure ShowIndexes;
    procedure ShowDeclaredIndexes;
    procedure ShowAutomaticIndexes;
    procedure SelectIndex(const AIndex: TTEntityIndex);
    procedure ShowColumns;
    procedure AddIndexColumns(const AIndex: TTEntityIndex);
    procedure AddOtherColumns(const AIndex: TTEntityIndex);
    procedure AddAutomaticColumns;
    function PropertyName(const AColumnName: String): String;
    procedure SelectColumn(const AColumn: TTAbstractColumn);
    procedure RefreshSelectedIndex(const AColumn: TTAbstractColumn);
    procedure UpdateButtons;
    procedure CheckIndexes;
    procedure CheckNames;
    procedure CheckRequired(const AIndex: TTEntityIndex);
    procedure ClearEntityIndexes;
    procedure IndexesToEntity;
  strict protected
    function HelpPage: String; override;
  public
    constructor Create(
      const AEntities: TTEntities; const AEntity: TTEntity); reintroduce;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    class function ShowDialog(
      const AEntities: TTEntities; const AEntity: TTEntity): Boolean;
  end;

implementation

{$R *.dfm}

{ TTDesignIndexesForm }

constructor TTDesignIndexesForm.Create(
  const AEntities: TTEntities; const AEntity: TTEntity);
begin
  inherited Create(nil);
  FEntities := AEntities;
  FEntity := AEntity;
  FIndexes := TObjectList<TTEntityIndex>.Create(True);
  FAutomaticIndexes := TList<TTIndex>.Create;
  FValidator := TTValidator.Create;
end;

destructor TTDesignIndexesForm.Destroy;
begin
  FValidator.Free;
  FAutomaticIndexes.Free;
  FIndexes.Free;
  inherited Destroy;
end;

procedure TTDesignIndexesForm.AfterConstruction;
begin
  inherited AfterConstruction;
  CopyIndexes;
  CollectAutomaticIndexes;
  ShowIndexes;
  ShowColumns;
  UpdateButtons;
end;

procedure TTDesignIndexesForm.CopyIndexes;
var
  LSource: TTEntityIndex;
begin
  for LSource in FEntity.Indexes.Indexes do
    CopyIndex(LSource);
end;

procedure TTDesignIndexesForm.CopyIndex(const ASource: TTEntityIndex);
var
  LIndex: TTEntityIndex;
begin
  LIndex := TTEntityIndex.Create(FEntity);
  try
    LIndex.Columns.AddRange(ASource.Columns);
    LIndex.Unique := ASource.Unique;
    FIndexes.Add(LIndex);
  except
    LIndex.Free;
    raise;
  end;
end;

procedure TTDesignIndexesForm.CollectAutomaticIndexes;
var
  LCreator: TTAbstractSQLCreator;
  LEntity: TTEntity;
  LIndex: TTIndex;
begin
  LCreator := TTSQLCreator.CreatorClass(TTSQLCreatorType.ctSQLite).Create;
  try
    for LEntity in FEntities.Entities do
      if LEntity.EntityStatus <> TTEntityStatus.esDeleted then
        LCreator.CollectIndexes(LEntity);
    for LIndex in LCreator.Indexes do
      if (not LIndex.Declared) and
        SameText(LIndex.TableName, FEntity.TableName) then
        FAutomaticIndexes.Add(LIndex);
  finally
    LCreator.Free;
  end;
end;

function TTDesignIndexesForm.IsEligible(
  const AColumn: TTAbstractColumn; const AUnique: Boolean): Boolean;
begin
  if AColumn is TTColumn then
    result := not (TTColumn(AColumn).DataType in [
      dtPrimaryKey, dtVersion, dtMemo, dtBlob])
  else
    result := AColumn is TTLazyColumn;
  result := result and (AColumn.Required or not AUnique);
end;

function TTDesignIndexesForm.IsCovered(const AIndex: TTIndex): Boolean;
var
  LIndex: TTEntityIndex;
begin
  result := False;
  for LIndex in FIndexes do
    if (LIndex.Columns.Count > 0) and
      SameText(LIndex.Columns[0].ColumnName, AIndex.ColumnName) then
      result := True;
end;

function TTDesignIndexesForm.SelectedIndex: TTEntityIndex;
var
  LItem: TListItem;
begin
  result := nil;
  LItem := IndexesListView.Selected;
  if Assigned(LItem) then
    result := TTEntityIndex(LItem.Data);
end;

function TTDesignIndexesForm.SelectedColumn: TTAbstractColumn;
var
  LPosition: Integer;
begin
  result := nil;
  LPosition := ColumnsCheckListBox.ItemIndex;
  if LPosition >= 0 then
    result := TTAbstractColumn(ColumnsCheckListBox.Items.Objects[LPosition]);
end;

procedure TTDesignIndexesForm.ShowIndexes;
begin
  IndexesListView.Items.BeginUpdate;
  try
    IndexesListView.Items.Clear;
    ShowDeclaredIndexes;
    ShowAutomaticIndexes;
  finally
    IndexesListView.Items.EndUpdate;
  end;
end;

procedure TTDesignIndexesForm.ShowDeclaredIndexes;
var
  LIndex: TTEntityIndex;
  LItem: TListItem;
begin
  for LIndex in FIndexes do
  begin
    LItem := IndexesListView.Items.Add;
    LItem.Caption := LIndex.IndexName(FEntity.TableName);
    LItem.Data := LIndex;
  end;
end;

procedure TTDesignIndexesForm.ShowAutomaticIndexes;
var
  LIndex: TTIndex;
  LItem: TListItem;
begin
  for LIndex in FAutomaticIndexes do
  begin
    LItem := IndexesListView.Items.Add;
    LItem.Caption := LIndex.Name;
    LItem.Data := nil;
  end;
end;

procedure TTDesignIndexesForm.SelectIndex(const AIndex: TTEntityIndex);
var
  LItem: TListItem;
begin
  for LItem in IndexesListView.Items do
    if LItem.Data = AIndex then
    begin
      IndexesListView.Selected := LItem;
      IndexesListView.ItemFocused := LItem;
      LItem.MakeVisible(False);
    end;
end;

procedure TTDesignIndexesForm.ShowColumns;
var
  LIndex: TTEntityIndex;
begin
  LIndex := SelectedIndex;
  ColumnsCheckListBox.Items.BeginUpdate;
  try
    ColumnsCheckListBox.Items.Clear;
    if Assigned(LIndex) then
    begin
      AddIndexColumns(LIndex);
      AddOtherColumns(LIndex);
    end
    else
      AddAutomaticColumns;
  finally
    ColumnsCheckListBox.Items.EndUpdate;
  end;
  ColumnsCheckListBox.Enabled := Assigned(LIndex);
  UniqueCheckBox.Checked := Assigned(LIndex) and LIndex.Unique;
end;

procedure TTDesignIndexesForm.AddIndexColumns(const AIndex: TTEntityIndex);
var
  LColumn: TTAbstractColumn;
  LPosition: Integer;
begin
  for LColumn in AIndex.Columns do
  begin
    LPosition := ColumnsCheckListBox.Items.AddObject(LColumn.Name, LColumn);
    ColumnsCheckListBox.Checked[LPosition] := True;
  end;
end;

procedure TTDesignIndexesForm.AddOtherColumns(const AIndex: TTEntityIndex);
var
  LColumn: TTAbstractColumn;
begin
  for LColumn in FEntity.Columns.Columns do
    if IsEligible(LColumn, AIndex.Unique) and
      (not AIndex.Contains(LColumn)) then
      ColumnsCheckListBox.Items.AddObject(LColumn.Name, LColumn);
end;

procedure TTDesignIndexesForm.AddAutomaticColumns;
var
  LItem: TListItem;
  LColumnName: String;
  LPosition: Integer;
begin
  LItem := IndexesListView.Selected;
  if Assigned(LItem) and (LItem.Index >= FIndexes.Count) then
    for LColumnName in
      FAutomaticIndexes[LItem.Index - FIndexes.Count].ColumnNames do
    begin
      LPosition := ColumnsCheckListBox.Items.Add(PropertyName(LColumnName));
      ColumnsCheckListBox.Checked[LPosition] := True;
    end;
end;

function TTDesignIndexesForm.PropertyName(const AColumnName: String): String;
var
  LColumn: TTAbstractColumn;
begin
  result := AColumnName;
  for LColumn in FEntity.Columns.Columns do
    if (not (LColumn is TTLazyListColumn)) and
      SameText(LColumn.ColumnName, AColumnName) then
      result := LColumn.Name;
end;

procedure TTDesignIndexesForm.SelectColumn(const AColumn: TTAbstractColumn);
begin
  ColumnsCheckListBox.ItemIndex :=
    ColumnsCheckListBox.Items.IndexOfObject(AColumn);
end;

procedure TTDesignIndexesForm.RefreshSelectedIndex(
  const AColumn: TTAbstractColumn);
var
  LIndex: TTEntityIndex;
begin
  LIndex := SelectedIndex;
  if Assigned(LIndex) then
    IndexesListView.Selected.Caption := LIndex.IndexName(FEntity.TableName);
  IndexesListView.Invalidate;
  ShowColumns;
  SelectColumn(AColumn);
  UpdateButtons;
end;

procedure TTDesignIndexesForm.UpdateButtons;
var
  LIndex: TTEntityIndex;
  LColumn: TTAbstractColumn;
begin
  LIndex := SelectedIndex;
  LColumn := SelectedColumn;
  DeleteIndexButton.Enabled := Assigned(LIndex);
  UniqueCheckBox.Enabled := Assigned(LIndex);
  MoveColumnUpButton.Enabled :=
    Assigned(LIndex) and Assigned(LColumn) and LIndex.CanMoveUp(LColumn);
  MoveColumnDownButton.Enabled :=
    Assigned(LIndex) and Assigned(LColumn) and LIndex.CanMoveDown(LColumn);
end;

procedure TTDesignIndexesForm.AddIndexButtonClick(Sender: TObject);
var
  LIndex: TTEntityIndex;
begin
  LIndex := TTEntityIndex.Create(FEntity);
  try
    FIndexes.Add(LIndex);
  except
    LIndex.Free;
    raise;
  end;
  ShowIndexes;
  SelectIndex(LIndex);
end;

procedure TTDesignIndexesForm.DeleteIndexButtonClick(Sender: TObject);
var
  LIndex: TTEntityIndex;
begin
  LIndex := SelectedIndex;
  if Assigned(LIndex) then
  begin
    FIndexes.Remove(LIndex);
    ShowIndexes;
    ShowColumns;
    UpdateButtons;
  end;
end;

procedure TTDesignIndexesForm.IndexesListViewSelectItem(
  Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  ShowColumns;
  UpdateButtons;
end;

procedure TTDesignIndexesForm.IndexesListViewCustomDrawItem(
  Sender: TCustomListView;
  Item: TListItem;
  State: TCustomDrawState;
  var DefaultDraw: Boolean);
var
  LPosition: Integer;
begin
  DefaultDraw := True;
  LPosition := Item.Index - FIndexes.Count;
  if (LPosition >= 0) and IsCovered(FAutomaticIndexes[LPosition]) then
  begin
    DrawCovered(Sender.Canvas, Item);
    DefaultDraw := False;
  end;
end;

procedure TTDesignIndexesForm.DrawCovered(
  const ACanvas: TCanvas; const AItem: TListItem);
const
  TextMargin = 6;
  Backgrounds: array [Boolean] of TColor = (clWindow, clHighlight);
  Texts: array [Boolean] of TColor = (clWindowText, clHighlightText);
var
  LRect: TRect;
begin
  ACanvas.Brush.Color := TTThemingServices.Instance.GetSystemColor(
    Backgrounds[AItem.Selected]);
  ACanvas.Font.Color := TTThemingServices.Instance.GetSystemColor(
    Texts[AItem.Selected]);
  ACanvas.Font.Style := [fsStrikeOut];
  LRect := AItem.DisplayRect(TDisplayCode.drBounds);
  ACanvas.FillRect(LRect);
  ACanvas.TextOut(
    LRect.Left + TextMargin,
    LRect.Top + (LRect.Height - ACanvas.TextHeight(AItem.Caption)) div 2,
    AItem.Caption);
end;

procedure TTDesignIndexesForm.ColumnsCheckListBoxClick(Sender: TObject);
begin
  UpdateButtons;
end;

procedure TTDesignIndexesForm.ColumnsCheckListBoxClickCheck(Sender: TObject);
var
  LIndex: TTEntityIndex;
  LColumn: TTAbstractColumn;
begin
  LIndex := SelectedIndex;
  LColumn := SelectedColumn;
  if Assigned(LIndex) and Assigned(LColumn) then
  begin
    if ColumnsCheckListBox.Checked[ColumnsCheckListBox.ItemIndex] then
      LIndex.AddColumn(LColumn)
    else
      LIndex.RemoveColumn(LColumn);
    RefreshSelectedIndex(LColumn);
  end;
end;

procedure TTDesignIndexesForm.MoveColumnUpButtonClick(Sender: TObject);
var
  LIndex: TTEntityIndex;
  LColumn: TTAbstractColumn;
begin
  LIndex := SelectedIndex;
  LColumn := SelectedColumn;
  if Assigned(LIndex) and Assigned(LColumn) then
  begin
    LIndex.MoveUp(LColumn);
    RefreshSelectedIndex(LColumn);
  end;
end;

procedure TTDesignIndexesForm.MoveColumnDownButtonClick(Sender: TObject);
var
  LIndex: TTEntityIndex;
  LColumn: TTAbstractColumn;
begin
  LIndex := SelectedIndex;
  LColumn := SelectedColumn;
  if Assigned(LIndex) and Assigned(LColumn) then
  begin
    LIndex.MoveDown(LColumn);
    RefreshSelectedIndex(LColumn);
  end;
end;

procedure TTDesignIndexesForm.UniqueCheckBoxClick(Sender: TObject);
var
  LIndex: TTEntityIndex;
begin
  LIndex := SelectedIndex;
  if Assigned(LIndex) and (LIndex.Unique <> UniqueCheckBox.Checked) then
  begin
    LIndex.Unique := UniqueCheckBox.Checked;
    RefreshSelectedIndex(SelectedColumn);
  end;
end;

procedure TTDesignIndexesForm.CheckIndexes;
var
  LIndex: TTEntityIndex;
begin
  CheckNames;
  for LIndex in FIndexes do
    if LIndex.Unique then
      CheckRequired(LIndex);
end;

procedure TTDesignIndexesForm.CheckRequired(const AIndex: TTEntityIndex);
var
  LColumn: TTAbstractColumn;
begin
  for LColumn in AIndex.Columns do
    FValidator.Check(
      not LColumn.Required,
      Format(SNullableInUniqueIndex, [
        AIndex.IndexName(FEntity.TableName), LColumn.Name]));
end;

procedure TTDesignIndexesForm.CheckNames;
var
  LNames: TStringList;
  LIndex: TTEntityIndex;
  LName: String;
begin
  LNames := TStringList.Create;
  try
    for LIndex in FIndexes do
      if LIndex.Columns.Count > 0 then
      begin
        LName := LIndex.IndexName(FEntity.TableName);
        FValidator.Check(
          LNames.IndexOf(LName) >= 0,
          Format(SDuplicateIndex, [LName]));
        LNames.Add(LName);
      end;
  finally
    LNames.Free;
  end;
end;

procedure TTDesignIndexesForm.ClearEntityIndexes;
var
  LIndexes: TTEntityIndexes;
begin
  LIndexes := FEntity.Indexes;
  while LIndexes.Indexes.Count > 0 do
    LIndexes.DeleteIndex(LIndexes.Indexes[0]);
end;

procedure TTDesignIndexesForm.IndexesToEntity;
var
  LSource: TTEntityIndex;
  LIndex: TTEntityIndex;
  LColumn: TTAbstractColumn;
begin
  ClearEntityIndexes;
  for LSource in FIndexes do
    if LSource.Columns.Count > 0 then
    begin
      LIndex := FEntity.Indexes.AddIndex;
      LIndex.Unique := LSource.Unique;
      for LColumn in LSource.Columns do
        LIndex.AddColumn(LColumn);
    end;
end;

procedure TTDesignIndexesForm.SaveButtonClick(Sender: TObject);
begin
  FValidator.Clear;
  CheckIndexes;
  if not FValidator.IsValid then
    MessageDlg(FValidator.Messages, TMsgDlgType.mtError, [TMsgDlgBtn.mbOK], 0)
  else
  begin
    IndexesToEntity;
    ModalResult := mrOk;
  end;
end;

function TTDesignIndexesForm.HelpPage: String;
begin
  result := 'design/';
end;

class function TTDesignIndexesForm.ShowDialog(
  const AEntities: TTEntities; const AEntity: TTEntity): Boolean;
var
  LDialog: TTDesignIndexesForm;
begin
  LDialog := TTDesignIndexesForm.Create(AEntities, AEntity);
  try
    result := LDialog.ShowModal = mrOk;
  finally
    LDialog.Free;
  end;
end;

end.
