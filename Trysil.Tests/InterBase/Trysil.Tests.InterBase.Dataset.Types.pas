(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.InterBase.Dataset.Types;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Dataset.Types,
  Trysil.Tests.InterBase.Connection;

type

{ TTInterBaseDatasetTypesTests }

  [TestFixture]
  TTInterBaseDatasetTypesTests = class(TTAbstractDatasetTypesTests)
  strict protected
    function GetConnection: TTConnection; override;
  public
    [Setup]
    procedure Setup; override;

    [TearDown]
    procedure TearDown; override;
  end;

implementation

function TTInterBaseDatasetTypesTests.GetConnection: TTConnection;
begin
  result := TTInterBaseTestConnection.Connection;
end;

procedure TTInterBaseDatasetTypesTests.Setup;
begin
  inherited;
end;

procedure TTInterBaseDatasetTypesTests.TearDown;
begin
  inherited;
end;

end.
