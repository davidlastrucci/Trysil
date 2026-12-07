(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.TypedKey;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,

  Trysil.Types,
  Trysil.Attributes,
  Trysil.Context,
  Trysil.Data,

  Trysil.Tests.SQLite.Connection;

type

{ TTestTypedKeyID }

  TTestTypedKeyID = type TTPrimaryKey;

{ TTestTypedKey }

  [TTable('TypedKeysOnBigInt')]
  [TSequence('TypedKeysOnBigIntID')]
  TTestTypedKey = class
  strict private
    [TPrimaryKey]
    [TColumn('ID')]
    FID: TTestTypedKeyID;

    [TColumn('Name')]
    FName: String;

    [TVersionColumn]
    [TColumn('VersionID')]
    FVersionID: TTVersion;
  public
    property ID: TTestTypedKeyID read FID;
    property Name: String read FName write FName;
    property VersionID: TTVersion read FVersionID;
  end;

{ TTSQLiteTypedKeyTests }

  [TestFixture]
  TTSQLiteTypedKeyTests = class
  strict private
    FConnection: TTConnection;
    FContext: TTContext;

    procedure ClearTable;
    function InsertTypedKey(const AName: String): TTestTypedKeyID;
    procedure RenameTypedKey(
      const AID: TTestTypedKeyID; const AName: String);
    function NameOfTypedKey(const AID: TTestTypedKeyID): String;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure ATypedKeyIsReadBackFromABigIntColumn;

    [Test]
    procedure ATypedKeyIsUpdatedOnItsOwnBigIntRow;
  end;

implementation

{ TTSQLiteTypedKeyTests }

procedure TTSQLiteTypedKeyTests.Setup;
begin
  FConnection := TTSQLiteTestConnection.Connection;
  ClearTable;
  FContext := TTContext.Create(FConnection, False);
end;

procedure TTSQLiteTypedKeyTests.TearDown;
begin
  if Assigned(FContext) then
  begin
    FContext.Free;
    FContext := nil;
  end;
  ClearTable;
end;

procedure TTSQLiteTypedKeyTests.ClearTable;
begin
  FConnection.Execute('DELETE FROM TypedKeysOnBigInt');
end;

function TTSQLiteTypedKeyTests.InsertTypedKey(
  const AName: String): TTestTypedKeyID;
var
  LEntity: TTestTypedKey;
begin
  LEntity := FContext.CreateEntity<TTestTypedKey>();
  try
    LEntity.Name := AName;
    FContext.Insert<TTestTypedKey>(LEntity);
    result := LEntity.ID;
  finally
    FContext.FreeEntity<TTestTypedKey>(LEntity);
  end;
end;

procedure TTSQLiteTypedKeyTests.RenameTypedKey(
  const AID: TTestTypedKeyID; const AName: String);
var
  LEntity: TTestTypedKey;
begin
  LEntity := FContext.Get<TTestTypedKey>(AID);
  try
    LEntity.Name := AName;
    FContext.Update<TTestTypedKey>(LEntity);
  finally
    FContext.FreeEntity<TTestTypedKey>(LEntity);
  end;
end;

function TTSQLiteTypedKeyTests.NameOfTypedKey(
  const AID: TTestTypedKeyID): String;
var
  LEntity: TTestTypedKey;
begin
  LEntity := FContext.Get<TTestTypedKey>(AID);
  try
    Assert.AreEqual<TTPrimaryKey>(
      AID,
      LEntity.ID,
      'The key read back is the key written');
    result := LEntity.Name;
  finally
    FContext.FreeEntity<TTestTypedKey>(LEntity);
  end;
end;

procedure TTSQLiteTypedKeyTests.ATypedKeyIsReadBackFromABigIntColumn;
var
  LID: TTestTypedKeyID;
begin
  LID := InsertTypedKey('First');

  Assert.IsTrue(LID > 0, 'CreateEntity gives the typed key its identity');
  Assert.AreEqual(
    'First',
    NameOfTypedKey(LID),
    'The mapping accepts a strong alias of TTPrimaryKey, so the alias has ' +
    'to survive the whole round trip, not only the mapping');
end;

procedure TTSQLiteTypedKeyTests.ATypedKeyIsUpdatedOnItsOwnBigIntRow;
var
  LFirst: TTestTypedKeyID;
  LSecond: TTestTypedKeyID;
begin
  LFirst := InsertTypedKey('First');
  LSecond := InsertTypedKey('Second');

  RenameTypedKey(LSecond, 'Renamed');

  Assert.AreEqual(
    'First',
    NameOfTypedKey(LFirst),
    'The update is keyed on the typed key: another row must not move');
  Assert.AreEqual('Renamed', NameOfTypedKey(LSecond));
end;

end.
