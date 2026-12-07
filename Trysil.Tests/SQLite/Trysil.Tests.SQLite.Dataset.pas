(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.Dataset;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.Variants,
  System.Rtti,
  Data.DB,
  DUnitX.TestFramework,

  Trysil.Exceptions,
  Trysil.Filter,
  Trysil.Data,
  Trysil.Data.FireDAC.SQLite,
  Trysil.Context,
  Trysil.Generics.Collections,
  Trysil.Lazy,
  Trysil.Dataset,

  Trysil.Tests.SQLite.Dataset.Model;

type

{ TTSQLiteDatasetTests }

  [TestFixture]
  TTSQLiteDatasetTests = class
  strict private
    FConnection: TTConnection;
    FContext: TTContext;
    FDataset: TTDataset<TTestProduct>;
    FCategories: TTDataset<TTestCategory>;
    FEagerCategories: TTDataset<TTestEagerCategory>;
    FValuedProducts: TTDataset<TTestValuedProduct>;
    FLastCategory: TTestCategory;

    procedure CreateDatabase;
    procedure OpenDataset;
    procedure OpenFilteredDataset(const AFilter: TTFilter);
    procedure FillNewRecord(const ACode: String);
    procedure InsertRecord(const ACode: String);
    function QueryValue(const ASQL: String): Variant;
    function QueryCount: Integer;
    function ReadCategoryName(const AProductID: Integer): String;
    procedure ShowOnlyInStock;
    procedure SortByDescription;
    procedure OpenMasterDetail;
    procedure OpenEagerMasterDetail;
    procedure OpenValuedProducts;
    function IsOtherDetailLoaded: Boolean;
    function ReadCodes: String;
    procedure SaveFreshDescription;
    procedure SaveFromStaleDataset(const AStale: TTDataset<TTestProduct>);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure OpenCreatesAFieldForEveryColumn;

    [Test]
    procedure OpenReadsEveryRow;

    [Test]
    procedure AFilterLimitsTheRows;

    [Test]
    procedure ADateIsReadInItsOwnFormat;

    [Test]
    procedure ANullDateIsNull;

    [Test]
    procedure NumbersAreReadExactly;

    [Test]
    procedure MemosAreRead;

    [Test]
    procedure AnEditedDateIsSaved;

    [Test]
    procedure AnInsertedRecordStartsEmpty;

    [Test]
    procedure AfterPostTheCursorIsOnTheInsertedRecord;

    [Test]
    procedure TwoInsertsGetDifferentIDs;

    [Test]
    procedure ApplyUpdatesCanBeCalledTwice;

    [Test]
    procedure CancelUpdatesRestoresTheSavedValues;

    [Test]
    procedure ApplyUpdatesKeepsTheCursorOnTheRecord;

    [Test]
    procedure AFailedValidationLeavesTheRecordUntouched;

    [Test]
    procedure AnEmptiedMemoIsSavedAsNull;

    [Test]
    procedure AMemoKeepsAccentsAndLineBreaks;

    [Test]
    procedure AnEmptyTableCanBeOpenedAndFilled;

    [Test]
    procedure DeletingTheFirstRecordMovesToTheNext;

    [Test]
    procedure DeletingTheLastRecordMovesToThePrevious;

    [Test]
    procedure ADeletedIDIsNotReused;

    [Test]
    procedure AStaleRecordCannotBeSaved;

    [Test]
    procedure ARelationIsReadAsItsID;

    [Test]
    procedure AChangedRelationIsSaved;

    [Test]
    procedure LocateMovesToTheRecordFound;

    [Test]
    procedure LocateCanIgnoreCaseAndMatchAPrefix;

    [Test]
    procedure LocateMatchesSeveralFields;

    [Test]
    procedure LocateLeavesTheCursorWhenNothingMatches;

    [Test]
    procedure LookupReadsWithoutMovingTheCursor;

    [Test]
    procedure LookupReturnsNullWhenNothingMatches;

    [Test]
    procedure APredicateHidesTheRecordsItRejects;

    [Test]
    procedure RecNoCountsOnlyTheVisibleRecords;

    [Test]
    procedure LocateSkipsTheHiddenRecords;

    [Test]
    procedure ClearingThePredicateShowsEveryRecord;

    [Test]
    procedure AnEditedRecordThatNoLongerMatchesIsHidden;

    [Test]
    procedure ThePredicateSurvivesApplyUpdates;

    [Test]
    procedure AComparisonSortsTheRecords;

    [Test]
    procedure SortingKeepsTheCurrentRecord;

    [Test]
    procedure AnEditedRecordMovesToItsPlace;

    [Test]
    procedure AnInsertedRecordGoesToItsPlace;

    [Test]
    procedure TheOrderSurvivesApplyUpdates;

    [Test]
    procedure TheOrderAppliesToTheVisibleRecords;

    [Test]
    procedure ADetailShowsTheRowsOfItsMaster;

    [Test]
    procedure AnInsertedDetailGetsTheMasterKey;

    [Test]
    procedure MovingTheMasterDiscardsUnsavedDetailChanges;

    [Test]
    procedure MasterApplyUpdatesSavesTheDetails;

    [Test]
    procedure TheDetailFollowsTheMasterAfterApplyUpdates;

    [Test]
    procedure FreeingTheMasterFirstClosesTheDetail;

    [Test]
    procedure OpeningADetailDoesNotLoadTheOtherDetails;

    [Test]
    procedure AnEagerDetailShowsTheRowsOfItsMaster;

    [Test]
    procedure AnInsertedEagerDetailGetsTheMasterKey;

    [Test]
    procedure ADatasetFieldShowsTheProperty;

    [Test]
    procedure ADatasetFieldFollowsTheEditedRecord;

    [Test]
    procedure ADatasetFieldIsReadOnly;

    [Test]
    procedure APropertyWithoutTheAttributeIsNoField;
  end;

implementation

const
  DatabaseFileName: String = 'Trysil.Tests.Dataset.db';

  DatabaseScript: array[0..8] of String = (
    'DROP TABLE IF EXISTS Products',

    'DROP TABLE IF EXISTS Categories',

    'CREATE TABLE Categories (' +
    ' ID INTEGER NOT NULL,' +
    ' Name VARCHAR(50) NOT NULL,' +
    ' VersionID INTEGER NOT NULL,' +
    ' PRIMARY KEY(ID))',

    'INSERT INTO Categories VALUES (1, ''Minuteria'', 0)',

    'INSERT INTO Categories VALUES (2, ''Ricambi'', 0)',

    'CREATE TABLE Products (' +
    ' ID INTEGER NOT NULL,' +
    ' Code VARCHAR(20) NOT NULL,' +
    ' Description VARCHAR(100) NOT NULL,' +
    ' Quantity INTEGER NOT NULL,' +
    ' Weight DOUBLE NOT NULL,' +
    ' Price DECIMAL(19,4) NOT NULL,' +
    ' ExpiryDate DATETIME NULL,' +
    ' Active BOOLEAN NOT NULL,' +
    ' Notes TEXT NULL,' +
    ' CategoryID INTEGER NULL,' +
    ' VersionID INTEGER NOT NULL,' +
    ' PRIMARY KEY(ID))',

    'INSERT INTO Products VALUES (1, ''P001'', ''Bulloni M8'',' +
    ' 120, 0.015, 0.35, ''2027-06-30'', 1, ''Zincati'', 1, 0)',

    'INSERT INTO Products VALUES (2, ''P002'', ''Viti autofilettanti'',' +
    ' 500, 0.004, 0.08, NULL, 1, NULL, 1, 0)',

    'INSERT INTO Products VALUES (3, ''P003'', ''Rondelle piane'',' +
    ' 0, 0.002, 0.02, NULL, 0, ''Fuori produzione'', 2, 0)');

  AccentedNotes: String =
    #$00C8' gi'#$00E0' perch'#$00E9#13#10#13#10'Seconda riga';

{ TTSQLiteDatasetTests }

procedure TTSQLiteDatasetTests.Setup;
var
  LConnectionName: String;
  LDatabaseFile: String;
begin
  LConnectionName := Format('TTSQLiteDatasetTests%s', [
    TGUID.NewGuid.ToString()]);
  LDatabaseFile := TPath.Combine(
    TPath.GetDirectoryName(ParamStr(0)), DatabaseFileName);

  TTSQLiteConnection.RegisterConnection(LConnectionName, LDatabaseFile);
  FConnection := TTSQLiteConnection.Create(LConnectionName);
  CreateDatabase;
  FContext := TTContext.Create(FConnection);
  FDataset := nil;
  FCategories := nil;
  FEagerCategories := nil;
  FValuedProducts := nil;
  FLastCategory := nil;
end;

procedure TTSQLiteDatasetTests.TearDown;
begin
  if Assigned(FDataset) then
    FDataset.Free;
  if Assigned(FCategories) then
    FCategories.Free;
  if Assigned(FEagerCategories) then
    FEagerCategories.Free;
  if Assigned(FValuedProducts) then
    FValuedProducts.Free;
  FContext.Free;
  FConnection.Free;
end;

procedure TTSQLiteDatasetTests.CreateDatabase;
var
  LStatement: String;
begin
  for LStatement in DatabaseScript do
    FConnection.Execute(LStatement);
end;

procedure TTSQLiteDatasetTests.OpenDataset;
begin
  FDataset := TTDataset<TTestProduct>.Create(FContext);
  FDataset.Open;
end;

procedure TTSQLiteDatasetTests.OpenFilteredDataset(const AFilter: TTFilter);
begin
  FDataset := TTDataset<TTestProduct>.Create(FContext, AFilter);
  FDataset.Open;
end;

procedure TTSQLiteDatasetTests.FillNewRecord(const ACode: String);
begin
  FDataset.FieldByName('Code').AsString := ACode;
  FDataset.FieldByName('Description').AsString :=
    Format('Description %s', [ACode]);
end;

procedure TTSQLiteDatasetTests.InsertRecord(const ACode: String);
begin
  FDataset.Insert;
  FillNewRecord(ACode);
  FDataset.Post;
end;

function TTSQLiteDatasetTests.QueryValue(const ASQL: String): Variant;
var
  LDataset: TDataSet;
begin
  LDataset := FConnection.CreateDataSet(ASQL, TTFilter.Empty());
  try
    result := LDataset.Fields[0].Value;
  finally
    LDataset.Free;
  end;
end;

function TTSQLiteDatasetTests.QueryCount: Integer;
begin
  result := QueryValue('SELECT COUNT(*) FROM Products');
end;

function TTSQLiteDatasetTests.ReadCategoryName(
  const AProductID: Integer): String;
var
  LContext: TTContext;
  LProduct: TTestProduct;
begin
  LContext := TTContext.Create(FConnection, False);
  try
    LProduct := LContext.Get<TTestProduct>(AProductID);
    try
      result := LProduct.Category.Entity.Name;
    finally
      LContext.FreeEntity<TTestProduct>(LProduct);
    end;
  finally
    LContext.Free;
  end;
end;

procedure TTSQLiteDatasetTests.ShowOnlyInStock;
begin
  FDataset.Predicate :=
    function(const AProduct: TTestProduct): Boolean
    begin
      result := AProduct.Quantity > 0;
    end;
end;

procedure TTSQLiteDatasetTests.SortByDescription;
begin
  FDataset.Comparison :=
    function(const ALeft, ARight: TTestProduct): Integer
    begin
      result := CompareText(ALeft.Description, ARight.Description);
    end;
end;

procedure TTSQLiteDatasetTests.OpenMasterDetail;
begin
  FCategories := TTDataset<TTestCategory>.Create(FContext);
  FCategories.Open;
  FDataset := FCategories.CreateDetail<TTestProduct>(
    function(const ACategory: TTestCategory): TTList<TTestProduct>
    begin
      FLastCategory := ACategory;
      result := ACategory.Products;
    end);
  FDataset.Open;
end;

procedure TTSQLiteDatasetTests.OpenEagerMasterDetail;
begin
  FEagerCategories := TTDataset<TTestEagerCategory>.Create(FContext);
  FEagerCategories.Open;
  FDataset := FEagerCategories.CreateDetail<TTestProduct>(
    function(const ACategory: TTestEagerCategory): TTList<TTestProduct>
    begin
      result := ACategory.Products;
    end);
  FDataset.Open;
end;

procedure TTSQLiteDatasetTests.OpenValuedProducts;
begin
  FValuedProducts := TTDataset<TTestValuedProduct>.Create(FContext);
  FValuedProducts.Open;
  FValuedProducts.First;
end;

function TTSQLiteDatasetTests.IsOtherDetailLoaded: Boolean;
var
  LContext: TRttiContext;
  LLazy: TObject;
  LList: TTObjectList<TTestProduct>;
begin
  LContext := TRttiContext.Create;
  LLazy := LContext.GetType(TTestCategory).GetField(
    'FOtherProducts').GetValue(FLastCategory).AsObject;
  LList := LContext.GetType(LLazy.ClassType).GetField(
    'FList').GetValue(LLazy).AsType<TTObjectList<TTestProduct>>();
  result := LList.IsValid;
end;

function TTSQLiteDatasetTests.ReadCodes: String;
begin
  result := String.Empty;
  FDataset.First;
  while not FDataset.Eof do
  begin
    result := Format('%s %s', [
      result, FDataset.FieldByName('Code').AsString]);
    FDataset.Next;
  end;
  result := result.Trim;
end;

procedure TTSQLiteDatasetTests.OpenCreatesAFieldForEveryColumn;
begin
  OpenDataset;
  Assert.AreEqual<Integer>(11, FDataset.FieldCount);
  Assert.IsNotNull(FDataset.FindField('Notes'));
end;

procedure TTSQLiteDatasetTests.OpenReadsEveryRow;
begin
  OpenDataset;
  Assert.AreEqual<Integer>(3, FDataset.RecordCount);
end;

procedure TTSQLiteDatasetTests.AFilterLimitsTheRows;
begin
  OpenFilteredDataset(TTFilter.Create('ID > 1'));
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
end;

procedure TTSQLiteDatasetTests.ADateIsReadInItsOwnFormat;
begin
  OpenDataset;
  FDataset.First;
  Assert.AreEqual<TDateTime>(
    EncodeDate(2027, 6, 30),
    FDataset.FieldByName('ExpiryDate').AsDateTime);
end;

procedure TTSQLiteDatasetTests.ANullDateIsNull;
begin
  OpenDataset;
  FDataset.RecNo := 2;
  Assert.IsTrue(FDataset.FieldByName('ExpiryDate').IsNull);
end;

procedure TTSQLiteDatasetTests.NumbersAreReadExactly;
begin
  OpenDataset;
  FDataset.First;
  Assert.AreEqual<Integer>(120, FDataset.FieldByName('Quantity').AsInteger);
  Assert.AreEqual<Double>(0.015, FDataset.FieldByName('Weight').AsFloat);
  Assert.AreEqual<Currency>(0.35, FDataset.FieldByName('Price').AsCurrency);
end;

procedure TTSQLiteDatasetTests.MemosAreRead;
begin
  OpenDataset;
  FDataset.First;
  Assert.AreEqual<String>('Zincati', FDataset.FieldByName('Notes').AsString);
  FDataset.RecNo := 2;
  Assert.IsTrue(FDataset.FieldByName('Notes').IsNull);
end;

procedure TTSQLiteDatasetTests.AnEditedDateIsSaved;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('ExpiryDate').AsDateTime := EncodeDate(2028, 1, 15);
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<TDateTime>(
    EncodeDate(2028, 1, 15),
    FDataset.FieldByName('ExpiryDate').AsDateTime);
end;

procedure TTSQLiteDatasetTests.AnInsertedRecordStartsEmpty;
begin
  OpenDataset;
  FDataset.RecNo := 2;
  FDataset.Insert;
  Assert.AreEqual<String>(
    String.Empty,
    FDataset.FieldByName('Code').AsString,
    'An Insert in the middle must not show the record that was selected');
  FDataset.Cancel;
end;

procedure TTSQLiteDatasetTests.AfterPostTheCursorIsOnTheInsertedRecord;
begin
  OpenDataset;
  FDataset.First;
  InsertRecord('P004');
  Assert.AreEqual<String>('P004', FDataset.FieldByName('Code').AsString);
  Assert.AreEqual<Integer>(4, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.TwoInsertsGetDifferentIDs;
var
  LFirstID: Integer;
begin
  OpenDataset;
  InsertRecord('P004');
  LFirstID := FDataset.FieldByName('ID').AsInteger;
  InsertRecord('P005');
  Assert.AreNotEqual<Integer>(
    LFirstID, FDataset.FieldByName('ID').AsInteger);

  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(5, QueryCount);
end;

procedure TTSQLiteDatasetTests.ApplyUpdatesCanBeCalledTwice;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Quantity').AsInteger := 1;
  FDataset.Post;
  FDataset.ApplyUpdates;

  FDataset.Edit;
  FDataset.FieldByName('Quantity').AsInteger := 2;
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<Integer>(
    2, QueryValue('SELECT Quantity FROM Products WHERE ID = 1'));
end;

procedure TTSQLiteDatasetTests.CancelUpdatesRestoresTheSavedValues;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Saved';
  FDataset.Post;
  FDataset.ApplyUpdates;

  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Not saved';
  FDataset.Post;
  FDataset.CancelUpdates;

  Assert.AreEqual<String>(
    'Saved', FDataset.FieldByName('Description').AsString);
end;

procedure TTSQLiteDatasetTests.ApplyUpdatesKeepsTheCursorOnTheRecord;
begin
  OpenDataset;
  FDataset.RecNo := 2;
  FDataset.Edit;
  FDataset.FieldByName('Quantity').AsInteger := 1;
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.AFailedValidationLeavesTheRecordUntouched;
var
  LRaised: Boolean;
begin
  LRaised := False;
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Code').AsString := String.Empty;
  try
    FDataset.Post;
  except
    on E: ETValidationException do
      LRaised := True;
  end;
  FDataset.Cancel;

  Assert.IsTrue(LRaised, 'An empty code must not pass validation');
  Assert.AreEqual<String>('P001', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.AnEmptiedMemoIsSavedAsNull;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Notes').AsString := String.Empty;
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<Integer>(
    1, QueryValue('SELECT Notes IS NULL FROM Products WHERE ID = 1'));
end;

procedure TTSQLiteDatasetTests.AMemoKeepsAccentsAndLineBreaks;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Notes').AsString := AccentedNotes;
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<String>(
    AccentedNotes,
    VarToStr(QueryValue('SELECT Notes FROM Products WHERE ID = 1')));
end;

procedure TTSQLiteDatasetTests.AnEmptyTableCanBeOpenedAndFilled;
begin
  FConnection.Execute('DELETE FROM Products');
  OpenDataset;
  Assert.IsTrue(FDataset.IsEmpty);
  Assert.AreEqual<String>(
    String.Empty, FDataset.FieldByName('Notes').AsString);

  InsertRecord('P001');
  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(1, QueryCount);
end;

procedure TTSQLiteDatasetTests.DeletingTheFirstRecordMovesToTheNext;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Delete;
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.DeletingTheLastRecordMovesToThePrevious;
begin
  OpenDataset;
  FDataset.Last;
  FDataset.Delete;
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.ADeletedIDIsNotReused;
begin
  OpenDataset;
  FDataset.Last;
  FDataset.Delete;
  FDataset.ApplyUpdates;

  InsertRecord('P004');
  Assert.AreNotEqual<Integer>(3, FDataset.FieldByName('ID').AsInteger);
  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(3, QueryCount);
end;

procedure TTSQLiteDatasetTests.SaveFreshDescription;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Fresh';
  FDataset.Post;
  FDataset.ApplyUpdates;
end;

procedure TTSQLiteDatasetTests.SaveFromStaleDataset(
  const AStale: TTDataset<TTestProduct>);
var
  LRaised: Boolean;
begin
  LRaised := False;
  AStale.First;
  AStale.Edit;
  AStale.FieldByName('Description').AsString := 'Stale';
  AStale.Post;
  try
    AStale.ApplyUpdates;
  except
    on E: ETConcurrentUpdateException do
      LRaised := True;
  end;

  Assert.IsTrue(LRaised, 'A record changed by someone else must not save');
  AStale.CancelUpdates;
  Assert.AreEqual<String>(
    'Fresh', AStale.FieldByName('Description').AsString);
end;

procedure TTSQLiteDatasetTests.AStaleRecordCannotBeSaved;
var
  LStaleContext: TTContext;
  LStale: TTDataset<TTestProduct>;
begin
  LStaleContext := TTContext.Create(FConnection);
  try
    LStale := TTDataset<TTestProduct>.Create(LStaleContext);
    try
      LStale.Open;
      SaveFreshDescription;
      SaveFromStaleDataset(LStale);
    finally
      LStale.Free;
    end;
  finally
    LStaleContext.Free;
  end;
end;

procedure TTSQLiteDatasetTests.ARelationIsReadAsItsID;
begin
  OpenDataset;
  FDataset.Last;
  Assert.AreEqual<TFieldType>(
    ftInteger, FDataset.FieldByName('CategoryID').DataType);
  Assert.AreEqual<Integer>(
    2, FDataset.FieldByName('CategoryID').AsInteger);
end;

procedure TTSQLiteDatasetTests.AChangedRelationIsSaved;
begin
  OpenDataset;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('CategoryID').AsInteger := 2;
  FDataset.Post;
  FDataset.ApplyUpdates;

  Assert.AreEqual<Integer>(
    2, QueryValue('SELECT CategoryID FROM Products WHERE ID = 1'));
  Assert.AreEqual<String>('Ricambi', ReadCategoryName(1));
end;

procedure TTSQLiteDatasetTests.LocateMovesToTheRecordFound;
begin
  OpenDataset;
  FDataset.First;
  Assert.IsTrue(FDataset.Locate('Code', 'P003', []));
  Assert.AreEqual<Integer>(3, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.LocateCanIgnoreCaseAndMatchAPrefix;
begin
  OpenDataset;
  Assert.IsFalse(FDataset.Locate('Description', 'viti', []));
  Assert.IsTrue(FDataset.Locate(
    'Description', 'viti', [loCaseInsensitive, loPartialKey]));
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.LocateMatchesSeveralFields;
begin
  OpenDataset;
  Assert.IsFalse(
    FDataset.Locate('CategoryID;Active', VarArrayOf([2, True]), []));
  Assert.IsTrue(
    FDataset.Locate('CategoryID;Active', VarArrayOf([1, True]), []));
  Assert.AreEqual<String>('P001', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.LocateLeavesTheCursorWhenNothingMatches;
begin
  OpenDataset;
  FDataset.RecNo := 2;
  Assert.IsFalse(FDataset.Locate('Code', 'P999', []));
  Assert.AreEqual<Integer>(2, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.LookupReadsWithoutMovingTheCursor;
begin
  OpenDataset;
  FDataset.First;
  Assert.AreEqual<String>(
    'Rondelle piane',
    VarToStr(FDataset.Lookup('Code', 'P003', 'Description')));
  Assert.AreEqual<Integer>(1, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.LookupReturnsNullWhenNothingMatches;
begin
  OpenDataset;
  Assert.IsTrue(VarIsNull(FDataset.Lookup('Code', 'P999', 'Description')));
end;

procedure TTSQLiteDatasetTests.APredicateHidesTheRecordsItRejects;
begin
  OpenDataset;
  ShowOnlyInStock;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
  Assert.AreEqual<String>('P001', FDataset.FieldByName('Code').AsString);
  FDataset.Next;
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
  FDataset.Next;
  Assert.IsTrue(FDataset.Eof);
end;

procedure TTSQLiteDatasetTests.RecNoCountsOnlyTheVisibleRecords;
begin
  OpenDataset;
  FDataset.Predicate :=
    function(const AProduct: TTestProduct): Boolean
    begin
      result := AProduct.Code <> 'P001';
    end;
  Assert.AreEqual<Integer>(1, FDataset.RecNo);
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
  FDataset.RecNo := 2;
  Assert.AreEqual<String>('P003', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.LocateSkipsTheHiddenRecords;
begin
  OpenDataset;
  ShowOnlyInStock;
  Assert.IsFalse(FDataset.Locate('Code', 'P003', []));
  Assert.IsTrue(VarIsNull(FDataset.Lookup('Code', 'P003', 'Description')));
end;

procedure TTSQLiteDatasetTests.ClearingThePredicateShowsEveryRecord;
begin
  OpenDataset;
  ShowOnlyInStock;
  FDataset.Predicate := nil;
  Assert.AreEqual<Integer>(3, FDataset.RecordCount);
end;

procedure TTSQLiteDatasetTests.AnEditedRecordThatNoLongerMatchesIsHidden;
begin
  OpenDataset;
  ShowOnlyInStock;
  FDataset.Edit;
  FDataset.FieldByName('Quantity').AsInteger := 0;
  FDataset.Post;
  Assert.AreEqual<Integer>(1, FDataset.RecordCount);
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.ThePredicateSurvivesApplyUpdates;
begin
  OpenDataset;
  ShowOnlyInStock;
  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Saved';
  FDataset.Post;
  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
  Assert.AreEqual<String>(
    'Saved', FDataset.FieldByName('Description').AsString);
end;

procedure TTSQLiteDatasetTests.AComparisonSortsTheRecords;
begin
  OpenDataset;
  SortByDescription;
  Assert.AreEqual<String>('P001 P003 P002', ReadCodes);
end;

procedure TTSQLiteDatasetTests.SortingKeepsTheCurrentRecord;
begin
  OpenDataset;
  FDataset.RecNo := 2;
  SortByDescription;
  Assert.AreEqual<String>('P002', FDataset.FieldByName('Code').AsString);
  Assert.AreEqual<Integer>(3, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.AnEditedRecordMovesToItsPlace;
begin
  OpenDataset;
  SortByDescription;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Zeta';
  FDataset.Post;
  Assert.AreEqual<String>('P001', FDataset.FieldByName('Code').AsString);
  Assert.AreEqual<Integer>(3, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.AnInsertedRecordGoesToItsPlace;
begin
  OpenDataset;
  SortByDescription;
  InsertRecord('P004');
  Assert.AreEqual<String>('P004', FDataset.FieldByName('Code').AsString);
  Assert.AreEqual<Integer>(2, FDataset.RecNo);
end;

procedure TTSQLiteDatasetTests.TheOrderSurvivesApplyUpdates;
begin
  OpenDataset;
  SortByDescription;
  FDataset.First;
  FDataset.Edit;
  FDataset.FieldByName('Quantity').AsInteger := 1;
  FDataset.Post;
  FDataset.ApplyUpdates;
  Assert.AreEqual<String>('P001 P003 P002', ReadCodes);
end;

procedure TTSQLiteDatasetTests.TheOrderAppliesToTheVisibleRecords;
begin
  OpenDataset;
  ShowOnlyInStock;
  FDataset.Comparison :=
    function(const ALeft, ARight: TTestProduct): Integer
    begin
      result := CompareText(ARight.Code, ALeft.Code);
    end;
  Assert.AreEqual<String>('P002 P001', ReadCodes);
end;

procedure TTSQLiteDatasetTests.ADetailShowsTheRowsOfItsMaster;
begin
  OpenMasterDetail;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
  FCategories.Next;
  Assert.AreEqual<Integer>(1, FDataset.RecordCount);
  Assert.AreEqual<String>('P003', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.AnInsertedDetailGetsTheMasterKey;
begin
  OpenMasterDetail;
  FCategories.Last;
  InsertRecord('P004');
  Assert.AreEqual<Integer>(
    2, FDataset.FieldByName('CategoryID').AsInteger);
  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(
    2, QueryValue('SELECT CategoryID FROM Products WHERE Code = ''P004'''));
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
end;

procedure TTSQLiteDatasetTests.MovingTheMasterDiscardsUnsavedDetailChanges;
begin
  OpenMasterDetail;
  FDataset.Edit;
  FDataset.FieldByName('Description').AsString := 'Lost';
  FCategories.Next;
  FCategories.Prior;
  Assert.AreEqual<String>(
    'Bulloni M8', FDataset.FieldByName('Description').AsString);
end;

procedure TTSQLiteDatasetTests.MasterApplyUpdatesSavesTheDetails;
var
  LCategoryID: Integer;
begin
  OpenMasterDetail;
  FCategories.Append;
  FCategories.FieldByName('Name').AsString := 'Nuova';
  FCategories.Post;
  LCategoryID := FCategories.FieldByName('ID').AsInteger;
  InsertRecord('P004');
  FCategories.ApplyUpdates;

  Assert.AreEqual<Integer>(1, QueryValue(Format(
    'SELECT COUNT(*) FROM Products WHERE CategoryID = %d', [LCategoryID])));
  Assert.AreEqual<String>('P004', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.TheDetailFollowsTheMasterAfterApplyUpdates;
begin
  OpenMasterDetail;
  FCategories.Edit;
  FCategories.FieldByName('Name').AsString := 'Bulloneria';
  FCategories.Post;
  FCategories.ApplyUpdates;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
end;

procedure TTSQLiteDatasetTests.FreeingTheMasterFirstClosesTheDetail;
begin
  OpenMasterDetail;
  FCategories.Free;
  FCategories := nil;
  Assert.IsFalse(FDataset.Active);
end;

procedure TTSQLiteDatasetTests.OpeningADetailDoesNotLoadTheOtherDetails;
begin
  OpenMasterDetail;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
  Assert.IsFalse(IsOtherDetailLoaded,
    'Finding the detail column must not load the other detail lists');
end;

procedure TTSQLiteDatasetTests.AnEagerDetailShowsTheRowsOfItsMaster;
begin
  OpenEagerMasterDetail;
  Assert.AreEqual<Integer>(2, FDataset.RecordCount);
  FEagerCategories.Next;
  Assert.AreEqual<Integer>(1, FDataset.RecordCount);
  Assert.AreEqual<String>('P003', FDataset.FieldByName('Code').AsString);
end;

procedure TTSQLiteDatasetTests.AnInsertedEagerDetailGetsTheMasterKey;
begin
  OpenEagerMasterDetail;
  FEagerCategories.Last;
  InsertRecord('P004');
  Assert.AreEqual<Integer>(
    2, FDataset.FieldByName('CategoryID').AsInteger);
  FDataset.ApplyUpdates;
  Assert.AreEqual<Integer>(
    2, QueryValue('SELECT CategoryID FROM Products WHERE Code = ''P004'''));
end;

procedure TTSQLiteDatasetTests.ADatasetFieldShowsTheProperty;
begin
  OpenValuedProducts;
  Assert.IsNotNull(FValuedProducts.FindField('StockValue'));
  Assert.AreEqual(
    42.0, FValuedProducts.FieldByName('StockValue').AsFloat, 0.0001);
end;

procedure TTSQLiteDatasetTests.ADatasetFieldFollowsTheEditedRecord;
begin
  OpenValuedProducts;
  FValuedProducts.Edit;
  FValuedProducts.FieldByName('Quantity').AsInteger := 10;
  Assert.AreEqual(
    3.5, FValuedProducts.FieldByName('StockValue').AsFloat, 0.0001);
  FValuedProducts.Cancel;
end;

procedure TTSQLiteDatasetTests.ADatasetFieldIsReadOnly;
begin
  OpenValuedProducts;
  Assert.IsTrue(FValuedProducts.FieldByName('StockValue').ReadOnly);
end;

procedure TTSQLiteDatasetTests.APropertyWithoutTheAttributeIsNoField;
begin
  OpenValuedProducts;
  Assert.IsNull(FValuedProducts.FindField('DoubleQuantity'));
  Assert.AreEqual<Integer>(6, FValuedProducts.FieldCount);
end;

end.
