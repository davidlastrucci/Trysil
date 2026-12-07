(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Vcl.StringGrid;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Grids,

  Trysil.Binding.List;

type

{ TTStringGridBinding<T> }

  TTStringGridBinding<T: class> = class(TTListBinding<T>)
  strict private
    FGrid: TStringGrid;
    FFixedCellClick: TFixedCellClickEvent;
    FNextRow: Integer;

    procedure GridFixedCellClick(Sender: TObject; ACol, ARow: Longint);
    procedure ClearRow(const ARow: Integer);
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

{ TTStringGridBinding<T> }

constructor TTStringGridBinding<T>.Create(
  const AContainer: TObject; const AGrid: TStringGrid);
begin
  FGrid := AGrid;
  inherited Create(AContainer, AGrid);
  FNextRow := FGrid.FixedRows;
  FFixedCellClick := FGrid.OnFixedCellClick;
  FGrid.OnFixedCellClick := GridFixedCellClick;
  FGrid.Options := FGrid.Options + [goFixedRowClick];
end;

constructor TTStringGridBinding<T>.Create(const AGrid: TStringGrid);
begin
  Create(nil, AGrid);
end;

destructor TTStringGridBinding<T>.Destroy;
begin
  FGrid.OnFixedCellClick := FFixedCellClick;
  inherited Destroy;
end;

procedure TTStringGridBinding<T>.GridFixedCellClick(
  Sender: TObject; ACol, ARow: Longint);
begin
  if (ARow < FGrid.FixedRows) and (ACol >= FGrid.FixedCols) then
    ColumnClicked(ACol - FGrid.FixedCols);
  if Assigned(FFixedCellClick) then
    FFixedCellClick(Sender, ACol, ARow);
end;

function TTStringGridBinding<T>.GetColumnCount: Integer;
begin
  result := FGrid.ColCount - FGrid.FixedCols;
end;

procedure TTStringGridBinding<T>.BeginUpdate;
begin
  // Do nothing
end;

procedure TTStringGridBinding<T>.EndUpdate;
begin
  FGrid.Invalidate;
end;

procedure TTStringGridBinding<T>.ClearRow(const ARow: Integer);
var
  LColumn: Integer;
begin
  for LColumn := FGrid.FixedCols to FGrid.ColCount - 1 do
  begin
    FGrid.Cells[LColumn, ARow] := String.Empty;
    FGrid.Objects[LColumn, ARow] := nil;
  end;
end;

procedure TTStringGridBinding<T>.ClearRows;
begin
  FGrid.RowCount := FGrid.FixedRows + 1;
  ClearRow(FGrid.FixedRows);
  FNextRow := FGrid.FixedRows;
end;

procedure TTStringGridBinding<T>.AddRow(
  const AEntity: T; const ATexts: TArray<String>);
var
  LIndex: Integer;
begin
  if FNextRow >= FGrid.RowCount then
    FGrid.RowCount := FNextRow + 1;
  for LIndex := 0 to High(ATexts) do
    FGrid.Cells[FGrid.FixedCols + LIndex, FNextRow] := ATexts[LIndex];
  FGrid.Objects[FGrid.FixedCols, FNextRow] := AEntity;
  Inc(FNextRow);
end;

function TTStringGridBinding<T>.GetSelectedEntity: T;
begin
  result := nil;
  if (FGrid.Row >= FGrid.FixedRows) and (FGrid.Row < FGrid.RowCount) then
    Pointer(result) := Pointer(FGrid.Objects[FGrid.FixedCols, FGrid.Row]);
end;

procedure TTStringGridBinding<T>.SelectEntity(const AEntity: T);
var
  LRow: Integer;
begin
  for LRow := FGrid.FixedRows to FGrid.RowCount - 1 do
    if Assigned(AEntity) and
      (Pointer(FGrid.Objects[FGrid.FixedCols, LRow]) = Pointer(AEntity)) then
      FGrid.Row := LRow;
end;

procedure TTStringGridBinding<T>.ShowSortIndicator(
  const AColumn: Integer; const ADescending: Boolean);
begin
  // Do nothing
end;

end.
