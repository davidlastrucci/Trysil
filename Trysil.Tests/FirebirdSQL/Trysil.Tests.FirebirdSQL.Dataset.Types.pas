(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.FirebirdSQL.Dataset.Types;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.FirebirdSQL.Connection;

type

{ TTFirebirdSQLDatasetTypesTests }

  [TestFixture]
  TTFirebirdSQLDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;
  end;

implementation

function TTFirebirdSQLDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTFirebirdSQLTestConnection.Connection;
end;

procedure TTFirebirdSQLDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTFirebirdSQLDatasetTypesTests.TearDown;
begin
  inherited;
end;

end.
