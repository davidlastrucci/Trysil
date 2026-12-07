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
  Data.DB,
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.SQLite.Connection;

type

{ TTSQLiteDatasetTypesTests }

  [TestFixture]
  TTSQLiteDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict private
    procedure CheckDataType(
      const AFieldName: String; const AExpected: TFieldType);
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;

    [Test]
    procedure EveryColumnHasItsNativeFieldType;
  end;

implementation

function TTSQLiteDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTSQLiteTestConnection.Connection;
end;

procedure TTSQLiteDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTSQLiteDatasetTypesTests.TearDown;
begin
  inherited;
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

procedure TTSQLiteDatasetTypesTests.EveryColumnHasItsNativeFieldType;
begin
  OpenField('Stamp');
  CheckDataType('Stamp', ftTimeStamp);
  CheckDataType('CalendarDay', ftDate);
  CheckDataType('TimeOfDay', ftTime);
  CheckDataType('LargeDecimal', ftFMTBcd);
  CheckDataType('SmallDecimal', ftBCD);
  CheckDataType('SingleValue', ftSingle);
  CheckDataType('Reference', ftGuid);
end;

end.
