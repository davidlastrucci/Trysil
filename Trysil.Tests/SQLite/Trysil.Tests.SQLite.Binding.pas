(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.Binding;

interface

uses
  DUnitX.TestFramework,

  Trysil.Data,

  Trysil.Tests.Abstract.Binding,
  Trysil.Tests.SQLite.Connection;

type

{ TTSQLiteBindingTests }

  [TestFixture]
  TTSQLiteBindingTests = class(TTAbstractBindingTests)
  strict protected
    function GetConnection: TTConnection; override;
  end;

implementation

function TTSQLiteBindingTests.GetConnection: TTConnection;
begin
  result := TTSQLiteTestConnection.Connection;
end;

end.
