(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Vcl.ListView;

interface

uses
  System.SysUtils,
  System.Classes,
  Winapi.Windows,
  Winapi.CommCtrl,
  Vcl.ComCtrls,

  Trysil.Binding.List;

type

{ TTListViewBinding<T> }

  TTListViewBinding<T: class> = class(TTListBinding<T>)
  strict private
    FListView: TListView;
    FColumnClick: TLVColumnClickEvent;

    procedure ListViewColumnClick(Sender: TObject; Column: TListColumn);
    procedure SetHeaderFormat(
      const AColumn: Integer; const AFormat: Integer);
    procedure ClearSortIndicators;
  strict protected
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
    destructor Destroy; override;
  end;

implementation

{ TTListViewBinding<T> }

constructor TTListViewBinding<T>.Create(
  const AContainer: TObject; const AListView: TListView);
begin
  FListView := AListView;
  inherited Create(AContainer, AListView);
  FColumnClick := FListView.OnColumnClick;
  FListView.OnColumnClick := ListViewColumnClick;
end;

constructor TTListViewBinding<T>.Create(const AListView: TListView);
begin
  Create(nil, AListView);
end;

destructor TTListViewBinding<T>.Destroy;
begin
  FListView.OnColumnClick := FColumnClick;
  inherited Destroy;
end;

procedure TTListViewBinding<T>.ListViewColumnClick(
  Sender: TObject; Column: TListColumn);
begin
  ColumnClicked(Column.Index);
  if Assigned(FColumnClick) then
    FColumnClick(Sender, Column);
end;

function TTListViewBinding<T>.GetColumnCount: Integer;
begin
  result := FListView.Columns.Count;
end;

procedure TTListViewBinding<T>.BeginUpdate;
begin
  FListView.Items.BeginUpdate;
end;

procedure TTListViewBinding<T>.EndUpdate;
begin
  FListView.Items.EndUpdate;
end;

procedure TTListViewBinding<T>.ClearRows;
begin
  FListView.Items.Clear;
end;

procedure TTListViewBinding<T>.AddRow(
  const AEntity: T; const ATexts: TArray<String>);
var
  LItem: TListItem;
  LIndex: Integer;
begin
  LItem := FListView.Items.Add;
  LItem.Data := Pointer(AEntity);
  LItem.Caption := ATexts[0];
  for LIndex := 1 to High(ATexts) do
    LItem.SubItems.Add(ATexts[LIndex]);
end;

function TTListViewBinding<T>.GetSelectedEntity: T;
begin
  result := nil;
  if Assigned(FListView.Selected) then
    Pointer(result) := FListView.Selected.Data;
end;

procedure TTListViewBinding<T>.SelectEntity(const AEntity: T);
var
  LItem: TListItem;
begin
  FListView.Selected := nil;
  for LItem in FListView.Items do
    if LItem.Data = Pointer(AEntity) then
    begin
      FListView.Selected := LItem;
      FListView.ItemFocused := LItem;
      LItem.MakeVisible(False);
    end;
end;

procedure TTListViewBinding<T>.SetHeaderFormat(
  const AColumn: Integer; const AFormat: Integer);
var
  LHeader: HWND;
  LItem: THDItem;
begin
  LHeader := ListView_GetHeader(FListView.Handle);
  ZeroMemory(@LItem, SizeOf(LItem));
  LItem.Mask := HDI_FORMAT;
  Header_GetItem(LHeader, AColumn, LItem);
  LItem.fmt := (LItem.fmt and not (HDF_SORTUP or HDF_SORTDOWN)) or AFormat;
  Header_SetItem(LHeader, AColumn, LItem);
end;

procedure TTListViewBinding<T>.ClearSortIndicators;
var
  LIndex: Integer;
begin
  for LIndex := 0 to FListView.Columns.Count - 1 do
    SetHeaderFormat(LIndex, 0);
end;

procedure TTListViewBinding<T>.ShowSortIndicator(
  const AColumn: Integer; const ADescending: Boolean);
const
  Formats: array [Boolean] of Integer = (HDF_SORTUP, HDF_SORTDOWN);
begin
  if FListView.HandleAllocated then
  begin
    ClearSortIndicators;
    if (AColumn >= 0) and (AColumn < FListView.Columns.Count) then
      SetHeaderFormat(AColumn, Formats[ADescending]);
  end;
end;

end.
