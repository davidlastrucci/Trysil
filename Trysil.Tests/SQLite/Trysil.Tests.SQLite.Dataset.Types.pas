(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.Dataset.Types;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.DateUtils,
  Data.DB,
  DUnitX.TestFramework,

  Trysil.Data,
  Trysil.Data.FireDAC.SQLite,
  Trysil.Context,
  Trysil.Dataset,

  Trysil.Tests.SQLite.Dataset.Model;

type

{ TTSQLiteDatasetTypesTests }

  [TestFixture]
  TTSQLiteDatasetTypesTests = class
  strict private
    FConnection: TTConnection;
    FContext: TTContext;
    FDataset: TTDataset<TTestMeasure>;

    procedure CreateDatabase;
    function OpenField(const AFieldName: String): TField;
    procedure SaveDateTime(
      const AFieldName: String; const AValue: TDateTime);
    procedure SaveFloat(const AFieldName: String; const AValue: Double);
    procedure CheckDataType(
      const AFieldName: String; const AExpected: TFieldType);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure ATimestampIsRead;

    [Test]
    procedure ATimestampIsSaved;

    [Test]
    procedure ADateIsRead;

    [Test]
    procedure ADateIsSaved;

    [Test]
    procedure ATimeIsRead;

    [Test]
    procedure ATimeIsSaved;

    [Test]
    procedure AWideDecimalIsRead;

    [Test]
    procedure AWideDecimalIsSaved;

    [Test]
    procedure ANarrowDecimalIsRead;

    [Test]
    procedure ANarrowDecimalIsSaved;

    [Test]
    procedure ASingleIsRead;

    [Test]
    procedure ASingleIsSaved;

    [Test]
    procedure AGuidIsRead;

    [Test]
    procedure AGuidIsSaved;
  end;

implementation

const
  DatabaseFileName: String = 'Trysil.Tests.SQLite.Dataset.Types.db';

  DatabaseScript: array[0..2] of String = (
    'DROP TABLE IF EXISTS Measures',

    'CREATE TABLE Measures (' +
    ' ID INTEGER NOT NULL,' +
    ' Stamp TIMESTAMP NOT NULL,' +
    ' Day DATE NOT NULL,' +
    ' TimeOfDay TIME NOT NULL,' +
    ' LargeDecimal DECIMAL(19,4) NOT NULL,' +
    ' SmallDecimal DECIMAL(10,2) NOT NULL,' +
    ' SingleValue SINGLE NOT NULL,' +
    ' Reference GUID NOT NULL,' +
    ' VersionID INTEGER NOT NULL,' +
    ' PRIMARY KEY(ID))',

    'INSERT INTO Measures VALUES (1, ''2027-06-30 10:20:30'',' +
    ' ''2027-06-30'', ''10:20:30'', 12.3456, 12.34, 1.5,' +
    ' ''{3F2504E0-4F89-11D3-9A0C-0305E82C3301}'', 0)');

  Tolerance: Double = 0.000001;

  ReadGuid: String = '{3F2504E0-4F89-11D3-9A0C-0305E82C3301}';
  SavedGuid: String = '{9A6C1D2E-7B3F-4E8A-B5C4-1D2E3F4A5B6C}';

{ TTSQLiteDatasetTypesTests }

procedure TTSQLiteDatasetTypesTests.Setup;
var
  LConnectionName: String;
  LDatabaseFile: String;
begin
  LConnectionName := Format('TTSQLiteDatasetTypesTests%s', [
    TGUID.NewGuid.ToString()]);
  LDatabaseFile := TPath.Combine(
    TPath.GetDirectoryName(ParamStr(0)), DatabaseFileName);

  TTSQLiteConnection.RegisterConnection(LConnectionName, LDatabaseFile);
  FConnection := TTSQLiteConnection.Create(LConnectionName);
  CreateDatabase;
  FContext := TTContext.Create(FConnection);
  FDataset := nil;
end;

procedure TTSQLiteDatasetTypesTests.TearDown;
begin
  if Assigned(FDataset) then
    FDataset.Free;
  FContext.Free;
  FConnection.Free;
end;

procedure TTSQLiteDatasetTypesTests.CreateDatabase;
var
  LStatement: String;
begin
  for LStatement in DatabaseScript do
    FConnection.Execute(LStatement);
end;

function TTSQLiteDatasetTypesTests.OpenField(const AFieldName: String): TField;
begin
  FDataset := TTDataset<TTestMeasure>.Create(FContext);
  FDataset.Open;
  FDataset.First;
  result := FDataset.FieldByName(AFieldName);
end;

procedure TTSQLiteDatasetTypesTests.SaveDateTime(
  const AFieldName: String; const AValue: TDateTime);
begin
  OpenField(AFieldName);
  FDataset.Edit;
  FDataset.FieldByName(AFieldName).AsDateTime := AValue;
  FDataset.Post;
  FDataset.ApplyUpdates;
end;

procedure TTSQLiteDatasetTypesTests.SaveFloat(
  const AFieldName: String; const AValue: Double);
begin
  OpenField(AFieldName);
  FDataset.Edit;
  FDataset.FieldByName(AFieldName).AsFloat := AValue;
  FDataset.Post;
  FDataset.ApplyUpdates;
end;

procedure TTSQLiteDatasetTypesTests.CheckDataType(
  const AFieldName: String; const AExpected: TFieldType);
begin
  Assert.AreEqual<TFieldType>(
    AExpected,
    FDataset.FieldByName(AFieldName).DataType,
    Format('FireDAC did not map %s to the expected field type', [
      AFieldName]));
end;

procedure TTSQLiteDatasetTypesTests.ATimestampIsRead;
var
  LField: TField;
begin
  LField := OpenField('Stamp');
  CheckDataType('Stamp', ftTimeStamp);
  Assert.AreEqual<TDateTime>(
    EncodeDateTime(2027, 6, 30, 10, 20, 30, 0), LField.AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.ATimestampIsSaved;
begin
  SaveDateTime('Stamp', EncodeDateTime(2028, 1, 15, 8, 5, 0, 0));
  Assert.AreEqual<TDateTime>(
    EncodeDateTime(2028, 1, 15, 8, 5, 0, 0),
    FDataset.FieldByName('Stamp').AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.ADateIsRead;
var
  LField: TField;
begin
  LField := OpenField('Day');
  CheckDataType('Day', ftDate);
  Assert.AreEqual<TDateTime>(EncodeDate(2027, 6, 30), LField.AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.ADateIsSaved;
begin
  SaveDateTime('Day', EncodeDate(2028, 1, 15));
  Assert.AreEqual<TDateTime>(
    EncodeDate(2028, 1, 15), FDataset.FieldByName('Day').AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.ATimeIsRead;
var
  LField: TField;
begin
  LField := OpenField('TimeOfDay');
  CheckDataType('TimeOfDay', ftTime);
  Assert.AreEqual<TDateTime>(EncodeTime(10, 20, 30, 0), LField.AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.ATimeIsSaved;
begin
  SaveDateTime('TimeOfDay', EncodeTime(8, 5, 0, 0));
  Assert.AreEqual<TDateTime>(
    EncodeTime(8, 5, 0, 0), FDataset.FieldByName('TimeOfDay').AsDateTime);
end;

procedure TTSQLiteDatasetTypesTests.AWideDecimalIsRead;
var
  LField: TField;
begin
  LField := OpenField('LargeDecimal');
  CheckDataType('LargeDecimal', ftFMTBcd);
  Assert.AreEqual(12.3456, LField.AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.AWideDecimalIsSaved;
begin
  SaveFloat('LargeDecimal', 98.7654);
  Assert.AreEqual(
    98.7654, FDataset.FieldByName('LargeDecimal').AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.ANarrowDecimalIsRead;
var
  LField: TField;
begin
  LField := OpenField('SmallDecimal');
  CheckDataType('SmallDecimal', ftBCD);
  Assert.AreEqual(12.34, LField.AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.ANarrowDecimalIsSaved;
begin
  SaveFloat('SmallDecimal', 98.76);
  Assert.AreEqual(
    98.76, FDataset.FieldByName('SmallDecimal').AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.ASingleIsRead;
var
  LField: TField;
begin
  LField := OpenField('SingleValue');
  CheckDataType('SingleValue', ftSingle);
  Assert.AreEqual(1.5, LField.AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.ASingleIsSaved;
begin
  SaveFloat('SingleValue', 2.25);
  Assert.AreEqual(
    2.25, FDataset.FieldByName('SingleValue').AsFloat, Tolerance);
end;

procedure TTSQLiteDatasetTypesTests.AGuidIsRead;
var
  LField: TField;
begin
  LField := OpenField('Reference');
  CheckDataType('Reference', ftGuid);
  Assert.AreEqual<TGUID>(
    TGUID.Create(ReadGuid), TGuidField(LField).AsGuid);
end;

procedure TTSQLiteDatasetTypesTests.AGuidIsSaved;
begin
  OpenField('Reference');
  FDataset.Edit;
  TGuidField(FDataset.FieldByName('Reference')).AsGuid :=
    TGUID.Create(SavedGuid);
  FDataset.Post;
  FDataset.ApplyUpdates;
  Assert.AreEqual<TGUID>(
    TGUID.Create(SavedGuid),
    TGuidField(FDataset.FieldByName('Reference')).AsGuid);
end;

end.
