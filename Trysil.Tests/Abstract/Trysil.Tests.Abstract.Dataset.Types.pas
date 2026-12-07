(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.Abstract.Dataset.Types;

interface

uses
  System.SysUtils,
  System.DateUtils,
  Data.DB,
  DUnitX.TestFramework,

  Trysil.Context,
  Trysil.Dataset,

  Trysil.Tests.Abstract.Base,
  Trysil.Tests.Model;

type

{ TTAbstractDatasetTypesTests }

  TTAbstractDatasetTypesTests = class(TTAbstractBaseTests)
  strict protected
    FDataset: TTDataset<TTestMeasure>;

    procedure DeleteTables; override;
    procedure InsertMeasure;
    function OpenField(const AFieldName: String): TField;
    procedure SaveDateTime(
      const AFieldName: String; const AValue: TDateTime);
    procedure SaveFloat(const AFieldName: String; const AValue: Double);
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;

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
  Tolerance: Double = 0.000001;

  ReadGuid: String = '{3F2504E0-4F89-11D3-9A0C-0305E82C3301}';
  SavedGuid: String = '{9A6C1D2E-7B3F-4E8A-B5C4-1D2E3F4A5B6C}';

{ TTAbstractDatasetTypesTests }

procedure TTAbstractDatasetTypesTests.DeleteTables;
begin
  inherited;
  Connection.Execute('DELETE FROM Measures');
end;

procedure TTAbstractDatasetTypesTests.Setup;
begin
  inherited;
  FDataset := nil;
  InsertMeasure;
end;

procedure TTAbstractDatasetTypesTests.TearDown;
begin
  if Assigned(FDataset) then
    FDataset.Free;
  inherited;
end;

procedure TTAbstractDatasetTypesTests.InsertMeasure;
var
  LContext: TTContext;
  LMeasure: TTestMeasure;
begin
  LContext := TTContext.Create(Connection, False);
  try
    LMeasure := LContext.CreateEntity<TTestMeasure>();
    try
      LMeasure.Stamp := EncodeDateTime(2027, 6, 30, 10, 20, 30, 0);
      LMeasure.CalendarDay := EncodeDate(2027, 6, 30);
      LMeasure.TimeOfDay := EncodeTime(10, 20, 30, 0);
      LMeasure.LargeDecimal := 12.3456;
      LMeasure.SmallDecimal := 12.34;
      LMeasure.SingleValue := 1.5;
      LMeasure.Reference := TGUID.Create(ReadGuid);
      LContext.Insert<TTestMeasure>(LMeasure);
    finally
      LContext.FreeEntity<TTestMeasure>(LMeasure);
    end;
  finally
    LContext.Free;
  end;
end;

function TTAbstractDatasetTypesTests.OpenField(
  const AFieldName: String): TField;
begin
  FDataset := TTDataset<TTestMeasure>.Create(FContext);
  FDataset.Open;
  FDataset.First;
  result := FDataset.FieldByName(AFieldName);
end;

procedure TTAbstractDatasetTypesTests.SaveDateTime(
  const AFieldName: String; const AValue: TDateTime);
begin
  OpenField(AFieldName);
  FDataset.Edit;
  FDataset.FieldByName(AFieldName).AsDateTime := AValue;
  FDataset.Post;
  FDataset.ApplyUpdates;
end;

procedure TTAbstractDatasetTypesTests.SaveFloat(
  const AFieldName: String; const AValue: Double);
begin
  OpenField(AFieldName);
  FDataset.Edit;
  FDataset.FieldByName(AFieldName).AsFloat := AValue;
  FDataset.Post;
  FDataset.ApplyUpdates;
end;

procedure TTAbstractDatasetTypesTests.ATimestampIsRead;
begin
  Assert.AreEqual<TDateTime>(
    EncodeDateTime(2027, 6, 30, 10, 20, 30, 0),
    OpenField('Stamp').AsDateTime);
end;

procedure TTAbstractDatasetTypesTests.ATimestampIsSaved;
begin
  SaveDateTime('Stamp', EncodeDateTime(2028, 1, 15, 8, 5, 0, 0));
  Assert.AreEqual<TDateTime>(
    EncodeDateTime(2028, 1, 15, 8, 5, 0, 0),
    FDataset.FieldByName('Stamp').AsDateTime);
end;

procedure TTAbstractDatasetTypesTests.ADateIsRead;
begin
  Assert.AreEqual<TDateTime>(
    EncodeDate(2027, 6, 30), OpenField('CalendarDay').AsDateTime);
end;

procedure TTAbstractDatasetTypesTests.ADateIsSaved;
begin
  SaveDateTime('CalendarDay', EncodeDate(2028, 1, 15));
  Assert.AreEqual<TDateTime>(
    EncodeDate(2028, 1, 15), FDataset.FieldByName('CalendarDay').AsDateTime);
end;

procedure TTAbstractDatasetTypesTests.ATimeIsRead;
begin
  Assert.AreEqual<TDateTime>(
    EncodeTime(10, 20, 30, 0), TimeOf(OpenField('TimeOfDay').AsDateTime));
end;

procedure TTAbstractDatasetTypesTests.ATimeIsSaved;
begin
  SaveDateTime('TimeOfDay', EncodeTime(8, 5, 0, 0));
  Assert.AreEqual<TDateTime>(
    EncodeTime(8, 5, 0, 0),
    TimeOf(FDataset.FieldByName('TimeOfDay').AsDateTime));
end;

procedure TTAbstractDatasetTypesTests.AWideDecimalIsRead;
begin
  Assert.AreEqual(12.3456, OpenField('LargeDecimal').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.AWideDecimalIsSaved;
begin
  SaveFloat('LargeDecimal', 98.7654);
  Assert.AreEqual(
    98.7654, FDataset.FieldByName('LargeDecimal').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.ANarrowDecimalIsRead;
begin
  Assert.AreEqual(12.34, OpenField('SmallDecimal').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.ANarrowDecimalIsSaved;
begin
  SaveFloat('SmallDecimal', 98.76);
  Assert.AreEqual(
    98.76, FDataset.FieldByName('SmallDecimal').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.ASingleIsRead;
begin
  Assert.AreEqual(1.5, OpenField('SingleValue').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.ASingleIsSaved;
begin
  SaveFloat('SingleValue', 2.25);
  Assert.AreEqual(
    2.25, FDataset.FieldByName('SingleValue').AsFloat, Tolerance);
end;

procedure TTAbstractDatasetTypesTests.AGuidIsRead;
begin
  Assert.AreEqual<String>(
    ReadGuid, UpperCase(OpenField('Reference').AsString));
end;

procedure TTAbstractDatasetTypesTests.AGuidIsSaved;
begin
  OpenField('Reference');
  FDataset.Edit;
  FDataset.FieldByName('Reference').AsString := SavedGuid;
  FDataset.Post;
  FDataset.ApplyUpdates;
  Assert.AreEqual<String>(
    SavedGuid, UpperCase(FDataset.FieldByName('Reference').AsString));
end;

end.
