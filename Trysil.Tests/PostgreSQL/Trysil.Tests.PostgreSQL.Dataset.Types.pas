(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.PostgreSQL.Dataset.Types;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.PostgreSQL.Connection;

type

{ TTPostgreSQLDatasetTypesTests }

  [TestFixture]
  TTPostgreSQLDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;
  end;

implementation

function TTPostgreSQLDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTPostgreSQLTestConnection.Connection;
end;

procedure TTPostgreSQLDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTPostgreSQLDatasetTypesTests.TearDown;
begin
  inherited;
end;

end.
