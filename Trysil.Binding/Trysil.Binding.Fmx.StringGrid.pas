(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Fmx.StringGrid;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  FMX.Grid,

  Trysil.Binding.List;

type

{ TTFmxStringGridBinding<T> }

  TTFmxStringGridBinding<T: class> = class(TTListBinding<T>)
  strict private
    FGrid: TStringGrid;
    FHeaderClick: THeaderClick;
    FRows: TList<T>;

    procedure GridHeaderClick(Column: TColumn);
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
      const AContainer: TObject; const AGrid: TStringGrid); overload;
    constructor Create(const AGrid: TStringGrid); overload;
    destructor Destroy; override;
  end;

implementation

{ TTFmxStringGridBinding<T> }

constructor TTFmxStringGridBinding<T>.Create(
  const AContainer: TObject; const AGrid: TStringGrid);
begin
  FGrid := AGrid;
  FRows := TList<T>.Create;
  inherited Create(AContainer, AGrid);
  FHeaderClick := FGrid.OnHeaderClick;
  FGrid.OnHeaderClick := GridHeaderClick;
  FGrid.Options := FGrid.Options + [TGridOption.HeaderClick];
end;

constructor TTFmxStringGridBinding<T>.Create(const AGrid: TStringGrid);
begin
  Create(nil, AGrid);
end;

destructor TTFmxStringGridBinding<T>.Destroy;
begin
  if Assigned(FGrid) then
    FGrid.OnHeaderClick := FHeaderClick;
  FRows.Free;
  inherited Destroy;
end;

procedure TTFmxStringGridBinding<T>.GridHeaderClick(Column: TColumn);
begin
  ColumnClicked(Column.Index);
  if Assigned(FHeaderClick) then
    FHeaderClick(Column);
end;

function TTFmxStringGridBinding<T>.GetColumnCount: Integer;
begin
  result := FGrid.ColumnCount;
end;

procedure TTFmxStringGridBinding<T>.BeginUpdate;
begin
  FGrid.BeginUpdate;
end;

procedure TTFmxStringGridBinding<T>.EndUpdate;
begin
  FGrid.EndUpdate;
end;

procedure TTFmxStringGridBinding<T>.ClearRows;
begin
  FRows.Clear;
  FGrid.RowCount := 0;
end;

procedure TTFmxStringGridBinding<T>.AddRow(
  const AEntity: T; const ATexts: TArray<String>);
var
  LRow: Integer;
  LIndex: Integer;
begin
  LRow := FRows.Add(AEntity);
  FGrid.RowCount := FRows.Count;
  for LIndex := 0 to High(ATexts) do
    FGrid.Cells[LIndex, LRow] := ATexts[LIndex];
end;

function TTFmxStringGridBinding<T>.GetSelectedEntity: T;
begin
  result := nil;
  if (FGrid.Selected >= 0) and (FGrid.Selected < FRows.Count) then
    result := FRows[FGrid.Selected];
end;

procedure TTFmxStringGridBinding<T>.SelectEntity(const AEntity: T);
var
  LRow: Integer;
  LFound: Integer;
begin
  LFound := -1;
  for LRow := 0 to FRows.Count - 1 do
    if Assigned(AEntity) and (FRows[LRow] = AEntity) then
      LFound := LRow;
  FGrid.Selected := LFound;
end;

procedure TTFmxStringGridBinding<T>.ShowSortIndicator(
  const AColumn: Integer; const ADescending: Boolean);
begin
  // Do nothing
end;

end.
