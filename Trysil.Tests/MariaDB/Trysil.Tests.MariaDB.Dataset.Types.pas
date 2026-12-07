(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.MariaDB.Dataset.Types;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.MariaDB.Connection;

type

{ TTMariaDBDatasetTypesTests }

  [TestFixture]
  TTMariaDBDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;
  end;

implementation

function TTMariaDBDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTMariaDBTestConnection.Connection;
end;

procedure TTMariaDBDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTMariaDBDatasetTypesTests.TearDown;
begin
  inherited;
end;

end.
