(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Fmx.ListView;

interface

uses
  System.SysUtils,
  System.Classes,
  FMX.ListView.Types,
  FMX.ListView.Appearances,
  FMX.ListView,

  Trysil.Binding.Exceptions,
  Trysil.Binding.List;

type

{ TTFmxListViewBinding<T> }

  TTFmxListViewBinding<T: class> = class(TTListBinding<T>)
  strict private
    const TextItemName = 'Text';
    const DetailItemName = 'Detail';
  strict private
    FListView: TListView;

    function ObjectName(const AItemName: String): String;
    function HasObject(const AItemName: String): Boolean;
    procedure SetItemText(
      const AItem: TListViewItem;
      const AItemName: String;
      const AText: String);
  strict protected
    procedure CheckColumns; override;
    function GetColumnCount: Integer; override;
    procedure BeginUpdate; override;
    procedure EndUpdate; override;
    procedure ClearRows; override;
    procedure AddRow(
      const AEntity: T; const ATexts: TArray<String>); override;
    function GetSelectedEntity: T; override;
    procedure SelectEntity(const AEntity: T); override;
    procedure ShowSortIndicator(
      const AColumn: Integer; const ADescending: Boolean); override;
  public
    constructor Create(
      const AContainer: TObject; const AListView: TListView); overload;
    constructor Create(const AListView: TListView); overload;

    procedure AddItem(
      const APropertyPath: String; const AItemName: String); overload;
    procedure AddItem(
      const APropertyPath: String;
      const AItemName: String;
      const AFormat: String); overload;
  end;

implementation

{ TTFmxListViewBinding<T> }

constructor TTFmxListViewBinding<T>.Create(
  const AContainer: TObject; const AListView: TListView);
begin
  FListView := AListView;
  inherited Create(AContainer, AListView);
end;

constructor TTFmxListViewBinding<T>.Create(const AListView: TListView);
begin
  Create(nil, AListView);
end;

procedure TTFmxListViewBinding<T>.AddItem(
  const APropertyPath: String; const AItemName: String);
begin
  AddItem(APropertyPath, AItemName, String.Empty);
end;

procedure TTFmxListViewBinding<T>.AddItem(
  const APropertyPath: String;
  const AItemName: String;
  const AFormat: String);
begin
  Columns.Add(TTListBindingColumn.Create(APropertyPath, AFormat, AItemName));
end;

function TTFmxListViewBinding<T>.ObjectName(
  const AItemName: String): String;
begin
  if SameText(AItemName, TextItemName) then
    result := TListViewItem.TObjectNames.Text
  else if SameText(AItemName, DetailItemName) then
    result := TListViewItem.TObjectNames.Detail
  else
    result := AItemName;
end;

function TTFmxListViewBinding<T>.HasObject(const AItemName: String): Boolean;
var
  LName: String;
  LObject: TCommonObjectAppearance;
begin
  result := False;
  LName := ObjectName(AItemName);
  for LObject in FListView.ItemAppearanceObjects.ItemObjects.Objects do
    if SameText(LObject.Name, LName) and LObject.Visible then
      result := True;
end;

procedure TTFmxListViewBinding<T>.CheckColumns;
var
  LColumn: TTListBindingColumn;
begin
  if Columns.Count = 0 then
    raise ETBindingColumnsNotFound.Create(FListView.Name);
  for LColumn in Columns do
    if not HasObject(LColumn.ItemName) then
      raise ETBindingItemNotFound.Create(FListView.Name, LColumn.ItemName);
end;

function TTFmxListViewBinding<T>.GetColumnCount: Integer;
begin
  result := Columns.Count;
end;

procedure TTFmxListViewBinding<T>.BeginUpdate;
begin
  FListView.BeginUpdate;
end;

procedure TTFmxListViewBinding<T>.EndUpdate;
begin
  FListView.EndUpdate;
end;

procedure TTFmxListViewBinding<T>.ClearRows;
begin
  FListView.Items.Clear;
end;

procedure TTFmxListViewBinding<T>.SetItemText(
  const AItem: TListViewItem;
  const AItemName: String;
  const AText: String);
begin
  if SameText(AItemName, TextItemName) then
    AItem.Text := AText
  else if SameText(AItemName, DetailItemName) then
    AItem.Detail := AText
  else
    AItem.Data[AItemName] := AText;
end;

procedure TTFmxListViewBinding<T>.AddRow(
  const AEntity: T; const ATexts: TArray<String>);
var
  LItem: TListViewItem;
  LIndex: Integer;
begin
  LItem := FListView.Items.Add;
  LItem.TagObject := AEntity;
  for LIndex := 0 to High(ATexts) do
    SetItemText(LItem, Columns[LIndex].ItemName, ATexts[LIndex]);
end;

function TTFmxListViewBinding<T>.GetSelectedEntity: T;
begin
  result := nil;
  if Assigned(FListView.Selected) then
    Pointer(result) := Pointer(FListView.Selected.TagObject);
end;

procedure TTFmxListViewBinding<T>.SelectEntity(const AEntity: T);
var
  LIndex: Integer;
  LFound: Integer;
begin
  LFound := -1;
  for LIndex := 0 to FListView.Items.Count - 1 do
    if Assigned(AEntity) and
      (Pointer(FListView.Items[LIndex].TagObject) = Pointer(AEntity)) then
      LFound := LIndex;
  FListView.ItemIndex := LFound;
end;

procedure TTFmxListViewBinding<T>.ShowSortIndicator(
  const AColumn: Integer; const ADescending: Boolean);
begin
  // Do nothing
end;

end.
