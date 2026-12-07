(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.Oracle.Dataset.Types;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.Oracle.Connection;

type

{ TTOracleDatasetTypesTests }

  [TestFixture]
  TTOracleDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;
  end;

implementation

function TTOracleDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTOracleTestConnection.Connection;
end;

procedure TTOracleDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTOracleDatasetTypesTests.TearDown;
begin
  inherited;
end;

end.
