(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.ListBinding;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  System.SysUtils,
  System.Classes,
  System.DateUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,

  Trysil.Types,
  Trysil.Generics.Collections,
  Trysil.Binding.Attributes,
  Trysil.Binding.Exceptions,
  Trysil.Binding.List;

type

{ TTestListCountry }

  TTestListCountry = class
  strict private
    FName: String;
  public
    property Name: String read FName write FName;
  end;

{ TTestListRow }

  TTestListRow = class
  strict private
    FCode: String;
    FQuantity: Integer;
    FPrice: Double;
    FDay: TDateTime;
    FNotes: TTNullable<String>;
    FCountry: TTestListCountry;
  public
    property Code: String read FCode write FCode;
    property Quantity: Integer read FQuantity write FQuantity;
    property Price: Double read FPrice write FPrice;
    property Day: TDateTime read FDay write FDay;
    property Notes: TTNullable<String> read FNotes write FNotes;
    property Country: TTestListCountry read FCountry write FCountry;
  end;

{ TTestListControl }

  TTestListControl = class(TComponent)
  strict private
    FColumnCount: Integer;
    FRows: TList<TArray<String>>;
    FEntities: TList<TObject>;
    FSelectedIndex: Integer;
    FSortColumn: Integer;
    FSortDescending: Boolean;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property ColumnCount: Integer read FColumnCount write FColumnCount;
    property Rows: TList<TArray<String>> read FRows;
    property Entities: TList<TObject> read FEntities;
    property SelectedIndex: Integer read FSelectedIndex write FSelectedIndex;
    property SortColumn: Integer read FSortColumn write FSortColumn;
    property SortDescending: Boolean
      read FSortDescending write FSortDescending;
  end;

{ TTestListBinding }

  TTestListBinding = class(TTListBinding<TTestListRow>)
  strict private
    FControl: TTestListControl;
  strict protected
    function GetColumnCount: Integer; override;
    procedure BeginUpdate; override;
    procedure EndUpdate; override;
    procedure ClearRows; override;
    procedure AddRow(
      const AEntity: TTestListRow; const ATexts: TArray<String>); override;
    function GetSelectedEntity: TTestListRow; override;
    procedure SelectEntity(const AEntity: TTestListRow); override;
    procedure ShowSortIndicator(
      const AColumn: Integer; const ADescending: Boolean); override;
  public
    constructor Create(
      const AContainer: TObject; const AControl: TTestListControl); overload;
    constructor Create(const AControl: TTestListControl); overload;

    procedure ClickColumn(const AColumn: Integer);
  end;

{ TTestListForm }

  TTestListForm = class(TComponent)
  public
    [TBindColumn('Code')]
    [TBindColumn('Quantity')]
    [TBindColumn('Price', '0.00')]
    [TBindColumn('Day', 'yyyy-mm-dd')]
    [TBindColumn('Notes')]
    [TBindColumn('Country.Name')]
    FRows: TTestListControl;

    FPlain: TTestListControl;

    constructor Create(AOwner: TComponent); override;
  end;

{ TTSQLiteListBindingTests }

  [TestFixture]
  TTSQLiteListBindingTests = class
  strict private
    FForm: TTestListForm;
    FBinding: TTestListBinding;
    FItaly: TTestListCountry;
    FEntities: TObjectList<TTestListRow>;

    function AddRow(
      const ACode: String;
      const AQuantity: Integer;
      const APrice: Double): TTestListRow;
    function Cell(const ARow: Integer; const AColumn: Integer): String;
    function Codes: String;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure ApplyFillsOneRowPerEntity;

    [Test]
    procedure NumberColumnUsesTheFormat;

    [Test]
    procedure DateColumnUsesTheFormat;

    [Test]
    procedure NullNullableGivesEmptyCell;

    [Test]
    procedure NullableWithValueGivesItsText;

    [Test]
    procedure PathReadsTheRelatedObject;

    [Test]
    procedure EmptyLinkGivesEmptyCell;

    [Test]
    procedure SortComparesNumbersAsNumbers;

    [Test]
    procedure SortDescendingReversesTheRows;

    [Test]
    procedure EmptyValuesStayLastInBothDirections;

    [Test]
    procedure ColumnClickSortsThenReverses;

    [Test]
    procedure ColumnClickDoesNothingWhenSortingIsOff;

    [Test]
    procedure ApplyKeepsTheSort;

    [Test]
    procedure ApplyDoesNotReorderTheCallerList;

    [Test]
    procedure SelectedIsNilWithoutSelection;

    [Test]
    procedure SelectChoosesTheEntity;

    [Test]
    procedure SelectionSurvivesApply;

    [Test]
    procedure SelectWithPredicateChoosesTheMatch;

    [Test]
    procedure PredicateWithoutMatchClearsSelection;

    [Test]
    procedure ControlWithoutColumnsRaises;

    [Test]
    procedure WrongColumnCountRaises;

    [Test]
    procedure CodeColumnsFillTheRows;

    [Test]
    procedure ApplyWithoutColumnsRaises;

    [Test]
    procedure WrongCodeColumnCountRaisesOnApply;
  end;

implementation

{ TTestListControl }

constructor TTestListControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRows := TList<TArray<String>>.Create;
  FEntities := TList<TObject>.Create;
  FSelectedIndex := -1;
  FSortColumn := -1;
  FSortDescending := False;
end;

destructor TTestListControl.Destroy;
begin
  FEntities.Free;
  FRows.Free;
  inherited Destroy;
end;

{ TTestListBinding }

constructor TTestListBinding.Create(
  const AContainer: TObject; const AControl: TTestListControl);
begin
  FControl := AControl;
  inherited Create(AContainer, AControl);
end;

constructor TTestListBinding.Create(const AControl: TTestListControl);
begin
  Create(nil, AControl);
end;

function TTestListBinding.GetColumnCount: Integer;
begin
  result := FControl.ColumnCount;
end;

procedure TTestListBinding.BeginUpdate;
begin
  // Do nothing
end;

procedure TTestListBinding.EndUpdate;
begin
  // Do nothing
end;

procedure TTestListBinding.ClearRows;
begin
  FControl.Rows.Clear;
  FControl.Entities.Clear;
  FControl.SelectedIndex := -1;
end;

procedure TTestListBinding.AddRow(
  const AEntity: TTestListRow; const ATexts: TArray<String>);
begin
  FControl.Rows.Add(ATexts);
  FControl.Entities.Add(AEntity);
end;

function TTestListBinding.GetSelectedEntity: TTestListRow;
begin
  result := nil;
  if FControl.SelectedIndex >= 0 then
    result := TTestListRow(FControl.Entities[FControl.SelectedIndex]);
end;

procedure TTestListBinding.SelectEntity(const AEntity: TTestListRow);
begin
  FControl.SelectedIndex := FControl.Entities.IndexOf(AEntity);
end;

procedure TTestListBinding.ShowSortIndicator(
  const AColumn: Integer; const ADescending: Boolean);
begin
  FControl.SortColumn := AColumn;
  FControl.SortDescending := ADescending;
end;

procedure TTestListBinding.ClickColumn(const AColumn: Integer);
begin
  ColumnClicked(AColumn);
end;

{ TTestListForm }

constructor TTestListForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FRows := TTestListControl.Create(Self);
  FRows.Name := 'RowsControl';
  FRows.ColumnCount := 6;
  FPlain := TTestListControl.Create(Self);
  FPlain.Name := 'PlainControl';
  FPlain.ColumnCount := 1;
end;

{ TTSQLiteListBindingTests }

procedure TTSQLiteListBindingTests.Setup;
begin
  FForm := TTestListForm.Create(nil);
  FItaly := TTestListCountry.Create;
  FItaly.Name := 'Italy';
  FEntities := TObjectList<TTestListRow>.Create(True);
  AddRow('B', 9, 1.5).Country := FItaly;
  AddRow('A', 10, 12.25);
  AddRow('C', 2, 3).Notes := TTNullable<String>.Create('Fragile');
  FBinding := TTestListBinding.Create(FForm, FForm.FRows);
end;

procedure TTSQLiteListBindingTests.TearDown;
begin
  FBinding.Free;
  FEntities.Free;
  FItaly.Free;
  FForm.Free;
end;

function TTSQLiteListBindingTests.AddRow(
  const ACode: String;
  const AQuantity: Integer;
  const APrice: Double): TTestListRow;
begin
  result := TTestListRow.Create;
  try
    result.Code := ACode;
    result.Quantity := AQuantity;
    result.Price := APrice;
    result.Day := EncodeDate(2026, 11, 18);
    FEntities.Add(result);
  except
    result.Free;
    raise;
  end;
end;

function TTSQLiteListBindingTests.Cell(
  const ARow: Integer; const AColumn: Integer): String;
begin
  result := FForm.FRows.Rows[ARow][AColumn];
end;

function TTSQLiteListBindingTests.Codes: String;
var
  LIndex: Integer;
begin
  result := String.Empty;
  for LIndex := 0 to FForm.FRows.Rows.Count - 1 do
    result := Format('%s%s', [result, Cell(LIndex, 0)]);
end;

procedure TTSQLiteListBindingTests.ApplyFillsOneRowPerEntity;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<Integer>(3, FForm.FRows.Rows.Count);
  Assert.AreEqual<String>('BAC', Codes);
  Assert.AreEqual<Integer>(6, Length(FForm.FRows.Rows[0]));
end;

procedure TTSQLiteListBindingTests.NumberColumnUsesTheFormat;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>(FormatFloat('0.00', 12.25), Cell(1, 2));
end;

procedure TTSQLiteListBindingTests.DateColumnUsesTheFormat;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>('2026-11-18', Cell(0, 3));
end;

procedure TTSQLiteListBindingTests.NullNullableGivesEmptyCell;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>(String.Empty, Cell(0, 4));
end;

procedure TTSQLiteListBindingTests.NullableWithValueGivesItsText;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>('Fragile', Cell(2, 4));
end;

procedure TTSQLiteListBindingTests.PathReadsTheRelatedObject;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>('Italy', Cell(0, 5));
end;

procedure TTSQLiteListBindingTests.EmptyLinkGivesEmptyCell;
begin
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>(String.Empty, Cell(1, 5));
end;

procedure TTSQLiteListBindingTests.SortComparesNumbersAsNumbers;
begin
  FBinding.Apply(FEntities);
  FBinding.Sort(1, False);
  Assert.AreEqual<String>('CBA', Codes);
end;

procedure TTSQLiteListBindingTests.SortDescendingReversesTheRows;
begin
  FBinding.Apply(FEntities);
  FBinding.Sort(1, True);
  Assert.AreEqual<String>('ABC', Codes);
end;

procedure TTSQLiteListBindingTests.EmptyValuesStayLastInBothDirections;
begin
  FBinding.Apply(FEntities);
  FBinding.Sort(5, False);
  Assert.AreEqual<String>('B', Cell(0, 0));
  FBinding.Sort(5, True);
  Assert.AreEqual<String>('B', Cell(0, 0));
end;

procedure TTSQLiteListBindingTests.ColumnClickSortsThenReverses;
begin
  FBinding.Apply(FEntities);
  FBinding.ClickColumn(0);
  Assert.AreEqual<String>('ABC', Codes);
  Assert.IsFalse(FForm.FRows.SortDescending);
  FBinding.ClickColumn(0);
  Assert.AreEqual<String>('CBA', Codes);
  Assert.IsTrue(FForm.FRows.SortDescending);
  Assert.AreEqual<Integer>(0, FForm.FRows.SortColumn);
end;

procedure TTSQLiteListBindingTests.ColumnClickDoesNothingWhenSortingIsOff;
begin
  FBinding.SortOnColumnClick := False;
  FBinding.Apply(FEntities);
  FBinding.ClickColumn(0);
  Assert.AreEqual<String>('BAC', Codes);
end;

procedure TTSQLiteListBindingTests.ApplyKeepsTheSort;
begin
  FBinding.Apply(FEntities);
  FBinding.Sort(0, False);
  AddRow('0', 1, 1);
  FBinding.Apply(FEntities);
  Assert.AreEqual<String>('0ABC', Codes);
end;

procedure TTSQLiteListBindingTests.ApplyDoesNotReorderTheCallerList;
begin
  FBinding.Apply(FEntities);
  FBinding.Sort(0, False);
  Assert.AreEqual<String>('B', FEntities[0].Code);
end;

procedure TTSQLiteListBindingTests.SelectedIsNilWithoutSelection;
begin
  FBinding.Apply(FEntities);
  Assert.IsNull(FBinding.Selected);
end;

procedure TTSQLiteListBindingTests.SelectChoosesTheEntity;
begin
  FBinding.Apply(FEntities);
  FBinding.Select(FEntities[2]);
  Assert.AreSame(FEntities[2], FBinding.Selected);
end;

procedure TTSQLiteListBindingTests.SelectionSurvivesApply;
begin
  FBinding.Apply(FEntities);
  FBinding.Select(FEntities[1]);
  FBinding.Apply(FEntities);
  Assert.AreSame(FEntities[1], FBinding.Selected);
end;

procedure TTSQLiteListBindingTests.SelectWithPredicateChoosesTheMatch;
begin
  FBinding.Apply(FEntities);
  FBinding.Select(
    function(const ARow: TTestListRow): Boolean
    begin
      result := ARow.Code = 'C';
    end);
  Assert.AreSame(FEntities[2], FBinding.Selected);
end;

procedure TTSQLiteListBindingTests.PredicateWithoutMatchClearsSelection;
begin
  FBinding.Apply(FEntities);
  FBinding.Select(FEntities[0]);
  FBinding.Select(
    function(const ARow: TTestListRow): Boolean
    begin
      result := ARow.Code = 'Z';
    end);
  Assert.IsNull(FBinding.Selected);
end;

procedure TTSQLiteListBindingTests.ControlWithoutColumnsRaises;
var
  LRaised: Boolean;
begin
  LRaised := False;
  try
    TTestListBinding.Create(FForm, FForm.FPlain).Free;
  except
    on ETBindingColumnsNotFound do
      LRaised := True;
  end;
  Assert.IsTrue(LRaised);
end;

procedure TTSQLiteListBindingTests.WrongColumnCountRaises;
var
  LRaised: Boolean;
begin
  FForm.FRows.ColumnCount := 5;
  LRaised := False;
  try
    TTestListBinding.Create(FForm, FForm.FRows).Free;
  except
    on ETBindingColumnCount do
      LRaised := True;
  end;
  Assert.IsTrue(LRaised);
end;

procedure TTSQLiteListBindingTests.CodeColumnsFillTheRows;
var
  LBinding: TTestListBinding;
begin
  FForm.FPlain.ColumnCount := 2;
  LBinding := TTestListBinding.Create(FForm.FPlain);
  try
    LBinding.AddColumn('Code');
    LBinding.AddColumn('Country.Name');
    LBinding.Apply(FEntities);
    Assert.AreEqual<Integer>(3, FForm.FPlain.Rows.Count);
    Assert.AreEqual<String>('B', FForm.FPlain.Rows[0][0]);
    Assert.AreEqual<String>('Italy', FForm.FPlain.Rows[0][1]);
  finally
    LBinding.Free;
  end;
end;

procedure TTSQLiteListBindingTests.ApplyWithoutColumnsRaises;
var
  LBinding: TTestListBinding;
  LRaised: Boolean;
begin
  LRaised := False;
  LBinding := TTestListBinding.Create(FForm.FPlain);
  try
    try
      LBinding.Apply(FEntities);
    except
      on ETBindingColumnsNotFound do
        LRaised := True;
    end;
  finally
    LBinding.Free;
  end;
  Assert.IsTrue(LRaised);
end;

procedure TTSQLiteListBindingTests.WrongCodeColumnCountRaisesOnApply;
var
  LBinding: TTestListBinding;
  LRaised: Boolean;
begin
  LRaised := False;
  LBinding := TTestListBinding.Create(FForm.FPlain);
  try
    LBinding.AddColumn('Code');
    LBinding.AddColumn('Quantity');
    try
      LBinding.Apply(FEntities);
    except
      on ETBindingColumnCount do
        LRaised := True;
    end;
  finally
    LBinding.Free;
  end;
  Assert.IsTrue(LRaised);
end;

end.
