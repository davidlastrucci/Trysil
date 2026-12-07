program Trysil.Tests.Runner;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  DUnitX.TestFramework,
  FireDAC.ConsoleUI.Wait,
  Trysil.Tests.Config in 'Trysil.Tests.Config.pas',
  Trysil.Tests.Configuration in 'Trysil.Tests.Configuration.pas',
  Trysil.Tests.VendorLibrary in 'Trysil.Tests.VendorLibrary.pas',
  Trysil.Tests.Types in 'Trysil.Tests.Types.pas',
  Trysil.Tests.Data.Parameters in 'Trysil.Tests.Data.Parameters.pas',
  Trysil.Tests.Data.ConnectionPool in 'Trysil.Tests.Data.ConnectionPool.pas',
  Trysil.Tests.IdentityMap in 'Trysil.Tests.IdentityMap.pas',
  Trysil.Tests.Validation in 'Trysil.Tests.Validation.pas',
  Trysil.Tests.JSon.Values in 'Trysil.Tests.JSon.Values.pas',
  Trysil.Tests.Mapping in 'Trysil.Tests.Mapping.pas',
  Trysil.Tests.Filter in 'Trysil.Tests.Filter.pas',
  Trysil.Tests.Model in 'Trysil.Tests.Model.pas',
  Trysil.Tests.Model.Protected in 'Trysil.Tests.Model.Protected.pas',
  Trysil.Tests.Abstract.Base in 'Abstract\Trysil.Tests.Abstract.Base.pas',
  Trysil.Tests.Abstract.Crud in 'Abstract\Trysil.Tests.Abstract.Crud.pas',
  Trysil.Tests.Abstract.ChangeTracking in 'Abstract\Trysil.Tests.Abstract.ChangeTracking.pas',
  Trysil.Tests.Abstract.IdentityMap in 'Abstract\Trysil.Tests.Abstract.IdentityMap.pas',
  Trysil.Tests.Abstract.Validation in 'Abstract\Trysil.Tests.Abstract.Validation.pas',
  Trysil.Tests.Abstract.Join in 'Abstract\Trysil.Tests.Abstract.Join.pas',
  Trysil.Tests.Abstract.Session in 'Abstract\Trysil.Tests.Abstract.Session.pas',
  Trysil.Tests.Abstract.Transaction in 'Abstract\Trysil.Tests.Abstract.Transaction.pas',
  Trysil.Tests.Abstract.Lazy in 'Abstract\Trysil.Tests.Abstract.Lazy.pas',
  Trysil.Tests.Abstract.Events in 'Abstract\Trysil.Tests.Abstract.Events.pas',
  Trysil.Tests.Abstract.Relation in 'Abstract\Trysil.Tests.Abstract.Relation.pas',
  Trysil.Tests.Abstract.ContextApi in 'Abstract\Trysil.Tests.Abstract.ContextApi.pas',
  Trysil.Tests.Abstract.UpdateMode in 'Abstract\Trysil.Tests.Abstract.UpdateMode.pas',
  Trysil.Tests.Abstract.Binding in 'Abstract\Trysil.Tests.Abstract.Binding.pas',
  Trysil.Tests.Http.Exceptions in 'Trysil.Tests.Http.Exceptions.pas',
  Trysil.Tests.Cache in 'Trysil.Tests.Cache.pas',
  Trysil.Tests.LoadBalancing in 'Trysil.Tests.LoadBalancing.pas',
  Trysil.Tests.Http.JWT in 'Trysil.Tests.Http.JWT.pas',
  Trysil.Tests.Http.Authentication in 'Trysil.Tests.Http.Authentication.pas',
  Trysil.Tests.Http.JWT.RS256 in 'Trysil.Tests.Http.JWT.RS256.pas',
  Trysil.Tests.Http.Uri in 'Trysil.Tests.Http.Uri.pas',
  Trysil.Tests.Http.Language in 'Trysil.Tests.Http.Language.pas',
  Trysil.Tests.Http.Log in 'Trysil.Tests.Http.Log.pas',
  Trysil.Tests.Http.Filter in 'Trysil.Tests.Http.Filter.pas',
  Trysil.Tests.Http.MultiTenant in 'Trysil.Tests.Http.MultiTenant.pas',
  Trysil.Tests.Http.Harness in 'Trysil.Tests.Http.Harness.pas',
  Trysil.Tests.Http.Server in 'Trysil.Tests.Http.Server.pas',
  Trysil.Tests.OpenAPI in 'Trysil.Tests.OpenAPI.pas',
  Trysil.Tests.OpenAPISamples in 'Trysil.Tests.OpenAPISamples.pas',
  Trysil.Tests.Logger in 'Trysil.Tests.Logger.pas',
  Trysil.Tests.SqlServerParams in 'Trysil.Tests.SqlServerParams.pas',
  Trysil.Tests.Abstract.JSon in 'Abstract\Trysil.Tests.Abstract.JSon.pas',
  Trysil.Tests.Abstract.HttpEntity in 'Abstract\Trysil.Tests.Abstract.HttpEntity.pas',
  Trysil.Tests.Abstract.AllTypes in 'Abstract\Trysil.Tests.Abstract.AllTypes.pas',
  Trysil.Tests.Abstract.AllTypesJSon in 'Abstract\Trysil.Tests.Abstract.AllTypesJSon.pas',
  Trysil.Tests.Abstract.NullablePrimitives in 'Abstract\Trysil.Tests.Abstract.NullablePrimitives.pas',
  Trysil.Tests.Abstract.Time in 'Abstract\Trysil.Tests.Abstract.Time.pas',
  Trysil.Tests.Abstract.Dataset.Types in 'Abstract\Trysil.Tests.Abstract.Dataset.Types.pas',
  Trysil.Tests.Abstract.NullablePrimitivesJSon in 'Abstract\Trysil.Tests.Abstract.NullablePrimitivesJSon.pas',
  Trysil.Tests.SQLite.Connection in 'SQLite\Trysil.Tests.SQLite.Connection.pas',
  Trysil.Tests.SQLite.Crud in 'SQLite\Trysil.Tests.SQLite.Crud.pas',
  Trysil.Tests.SQLite.ChangeTracking in 'SQLite\Trysil.Tests.SQLite.ChangeTracking.pas',
  Trysil.Tests.SQLite.IdentityMap in 'SQLite\Trysil.Tests.SQLite.IdentityMap.pas',
  Trysil.Tests.SQLite.Validation in 'SQLite\Trysil.Tests.SQLite.Validation.pas',
  Trysil.Tests.SQLite.Join in 'SQLite\Trysil.Tests.SQLite.Join.pas',
  Trysil.Tests.SQLite.Session in 'SQLite\Trysil.Tests.SQLite.Session.pas',
  Trysil.Tests.SQLite.Transaction in 'SQLite\Trysil.Tests.SQLite.Transaction.pas',
  Trysil.Tests.SQLite.CommitFailure in 'SQLite\Trysil.Tests.SQLite.CommitFailure.pas',
  Trysil.Tests.SQLite.SequenceCeiling in 'SQLite\Trysil.Tests.SQLite.SequenceCeiling.pas',
  Trysil.Tests.SQLite.TypedKey in 'SQLite\Trysil.Tests.SQLite.TypedKey.pas',
  Trysil.Tests.SQLite.Time in 'SQLite\Trysil.Tests.SQLite.Time.pas',
  Trysil.Tests.SQLite.HttpFilter in 'SQLite\Trysil.Tests.SQLite.HttpFilter.pas',
  Trysil.Tests.SQLite.JSonReentrance in 'SQLite\Trysil.Tests.SQLite.JSonReentrance.pas',
  Trysil.Tests.SQLite.Lazy in 'SQLite\Trysil.Tests.SQLite.Lazy.pas',
  Trysil.Tests.SQLite.Events in 'SQLite\Trysil.Tests.SQLite.Events.pas',
  Trysil.Tests.SQLite.Relation in 'SQLite\Trysil.Tests.SQLite.Relation.pas',
  Trysil.Tests.SQLite.ContextApi in 'SQLite\Trysil.Tests.SQLite.ContextApi.pas',
  Trysil.Tests.SQLite.UpdateMode in 'SQLite\Trysil.Tests.SQLite.UpdateMode.pas',
  Trysil.Tests.SQLite.Binding in 'SQLite\Trysil.Tests.SQLite.Binding.pas',
  Trysil.Tests.SQLite.ListBinding in 'SQLite\Trysil.Tests.SQLite.ListBinding.pas',
  Trysil.Tests.SQLite.Dataset.Model in 'SQLite\Trysil.Tests.SQLite.Dataset.Model.pas',
  Trysil.Tests.SQLite.Dataset in 'SQLite\Trysil.Tests.SQLite.Dataset.pas',
  Trysil.Tests.SQLite.Dataset.Types in 'SQLite\Trysil.Tests.SQLite.Dataset.Types.pas',
  Trysil.Tests.SQLite.JSon in 'SQLite\Trysil.Tests.SQLite.JSon.pas',
  Trysil.Tests.SQLite.HttpEntity in 'SQLite\Trysil.Tests.SQLite.HttpEntity.pas',
  Trysil.Tests.SQLite.AllTypes in 'SQLite\Trysil.Tests.SQLite.AllTypes.pas',
  Trysil.Tests.SQLite.AllTypesJSon in 'SQLite\Trysil.Tests.SQLite.AllTypesJSon.pas',
  Trysil.Tests.SQLite.NullablePrimitives in 'SQLite\Trysil.Tests.SQLite.NullablePrimitives.pas',
  Trysil.Tests.SQLite.NullablePrimitivesJSon in 'SQLite\Trysil.Tests.SQLite.NullablePrimitivesJSon.pas',
  Trysil.Tests.SQLite.SqlSyntax in 'SQLite\Trysil.Tests.SQLite.SqlSyntax.pas',
  Trysil.Tests.SQLite.Register in 'SQLite\Trysil.Tests.SQLite.Register.pas',
  Trysil.Tests.SqlServer.Connection in 'SqlServer\Trysil.Tests.SqlServer.Connection.pas',
  Trysil.Tests.SqlServer.Crud in 'SqlServer\Trysil.Tests.SqlServer.Crud.pas',
  Trysil.Tests.SqlServer.ChangeTracking in 'SqlServer\Trysil.Tests.SqlServer.ChangeTracking.pas',
  Trysil.Tests.SqlServer.IdentityMap in 'SqlServer\Trysil.Tests.SqlServer.IdentityMap.pas',
  Trysil.Tests.SqlServer.Validation in 'SqlServer\Trysil.Tests.SqlServer.Validation.pas',
  Trysil.Tests.SqlServer.Join in 'SqlServer\Trysil.Tests.SqlServer.Join.pas',
  Trysil.Tests.SqlServer.Session in 'SqlServer\Trysil.Tests.SqlServer.Session.pas',
  Trysil.Tests.SqlServer.Transaction in 'SqlServer\Trysil.Tests.SqlServer.Transaction.pas',
  Trysil.Tests.SqlServer.Lazy in 'SqlServer\Trysil.Tests.SqlServer.Lazy.pas',
  Trysil.Tests.SqlServer.Events in 'SqlServer\Trysil.Tests.SqlServer.Events.pas',
  Trysil.Tests.SqlServer.Relation in 'SqlServer\Trysil.Tests.SqlServer.Relation.pas',
  Trysil.Tests.SqlServer.ContextApi in 'SqlServer\Trysil.Tests.SqlServer.ContextApi.pas',
  Trysil.Tests.SqlServer.UpdateMode in 'SqlServer\Trysil.Tests.SqlServer.UpdateMode.pas',
  Trysil.Tests.SqlServer.JSon in 'SqlServer\Trysil.Tests.SqlServer.JSon.pas',
  Trysil.Tests.SqlServer.HttpEntity in 'SqlServer\Trysil.Tests.SqlServer.HttpEntity.pas',
  Trysil.Tests.SqlServer.AllTypes in 'SqlServer\Trysil.Tests.SqlServer.AllTypes.pas',
  Trysil.Tests.SqlServer.AllTypesJSon in 'SqlServer\Trysil.Tests.SqlServer.AllTypesJSon.pas',
  Trysil.Tests.SqlServer.NullablePrimitives in 'SqlServer\Trysil.Tests.SqlServer.NullablePrimitives.pas',
  Trysil.Tests.SqlServer.Time in 'SqlServer\Trysil.Tests.SqlServer.Time.pas',
  Trysil.Tests.SqlServer.Dataset.Types in 'SqlServer\Trysil.Tests.SqlServer.Dataset.Types.pas',
  Trysil.Tests.SqlServer.NullablePrimitivesJSon in 'SqlServer\Trysil.Tests.SqlServer.NullablePrimitivesJSon.pas',
  Trysil.Tests.SqlServer.Params in 'SqlServer\Trysil.Tests.SqlServer.Params.pas',
  Trysil.Tests.SqlServer.SchemaName in 'SqlServer\Trysil.Tests.SqlServer.SchemaName.pas',
  Trysil.Tests.SqlServer.Register in 'SqlServer\Trysil.Tests.SqlServer.Register.pas',
  Trysil.Tests.PostgreSQL.Connection in 'PostgreSQL\Trysil.Tests.PostgreSQL.Connection.pas',
  Trysil.Tests.PostgreSQL.Crud in 'PostgreSQL\Trysil.Tests.PostgreSQL.Crud.pas',
  Trysil.Tests.PostgreSQL.ChangeTracking in 'PostgreSQL\Trysil.Tests.PostgreSQL.ChangeTracking.pas',
  Trysil.Tests.PostgreSQL.IdentityMap in 'PostgreSQL\Trysil.Tests.PostgreSQL.IdentityMap.pas',
  Trysil.Tests.PostgreSQL.Validation in 'PostgreSQL\Trysil.Tests.PostgreSQL.Validation.pas',
  Trysil.Tests.PostgreSQL.Join in 'PostgreSQL\Trysil.Tests.PostgreSQL.Join.pas',
  Trysil.Tests.PostgreSQL.Session in 'PostgreSQL\Trysil.Tests.PostgreSQL.Session.pas',
  Trysil.Tests.PostgreSQL.Transaction in 'PostgreSQL\Trysil.Tests.PostgreSQL.Transaction.pas',
  Trysil.Tests.PostgreSQL.Lazy in 'PostgreSQL\Trysil.Tests.PostgreSQL.Lazy.pas',
  Trysil.Tests.PostgreSQL.Events in 'PostgreSQL\Trysil.Tests.PostgreSQL.Events.pas',
  Trysil.Tests.PostgreSQL.Relation in 'PostgreSQL\Trysil.Tests.PostgreSQL.Relation.pas',
  Trysil.Tests.PostgreSQL.ContextApi in 'PostgreSQL\Trysil.Tests.PostgreSQL.ContextApi.pas',
  Trysil.Tests.PostgreSQL.UpdateMode in 'PostgreSQL\Trysil.Tests.PostgreSQL.UpdateMode.pas',
  Trysil.Tests.PostgreSQL.JSon in 'PostgreSQL\Trysil.Tests.PostgreSQL.JSon.pas',
  Trysil.Tests.PostgreSQL.HttpEntity in 'PostgreSQL\Trysil.Tests.PostgreSQL.HttpEntity.pas',
  Trysil.Tests.PostgreSQL.AllTypes in 'PostgreSQL\Trysil.Tests.PostgreSQL.AllTypes.pas',
  Trysil.Tests.PostgreSQL.AllTypesJSon in 'PostgreSQL\Trysil.Tests.PostgreSQL.AllTypesJSon.pas',
  Trysil.Tests.PostgreSQL.NullablePrimitives in 'PostgreSQL\Trysil.Tests.PostgreSQL.NullablePrimitives.pas',
  Trysil.Tests.PostgreSQL.Time in 'PostgreSQL\Trysil.Tests.PostgreSQL.Time.pas',
  Trysil.Tests.PostgreSQL.Dataset.Types in 'PostgreSQL\Trysil.Tests.PostgreSQL.Dataset.Types.pas',
  Trysil.Tests.PostgreSQL.NullablePrimitivesJSon in 'PostgreSQL\Trysil.Tests.PostgreSQL.NullablePrimitivesJSon.pas',
  Trysil.Tests.PostgreSQL.Register in 'PostgreSQL\Trysil.Tests.PostgreSQL.Register.pas',
  Trysil.Tests.FirebirdSQL.Connection in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Connection.pas',
  Trysil.Tests.FirebirdSQL.Crud in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Crud.pas',
  Trysil.Tests.FirebirdSQL.ChangeTracking in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.ChangeTracking.pas',
  Trysil.Tests.FirebirdSQL.IdentityMap in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.IdentityMap.pas',
  Trysil.Tests.FirebirdSQL.Validation in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Validation.pas',
  Trysil.Tests.FirebirdSQL.Join in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Join.pas',
  Trysil.Tests.FirebirdSQL.Session in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Session.pas',
  Trysil.Tests.FirebirdSQL.Transaction in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Transaction.pas',
  Trysil.Tests.FirebirdSQL.Lazy in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Lazy.pas',
  Trysil.Tests.FirebirdSQL.Events in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Events.pas',
  Trysil.Tests.FirebirdSQL.Relation in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Relation.pas',
  Trysil.Tests.FirebirdSQL.ContextApi in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.ContextApi.pas',
  Trysil.Tests.FirebirdSQL.UpdateMode in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.UpdateMode.pas',
  Trysil.Tests.FirebirdSQL.JSon in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.JSon.pas',
  Trysil.Tests.FirebirdSQL.HttpEntity in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.HttpEntity.pas',
  Trysil.Tests.FirebirdSQL.AllTypes in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.AllTypes.pas',
  Trysil.Tests.FirebirdSQL.AllTypesJSon in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.AllTypesJSon.pas',
  Trysil.Tests.FirebirdSQL.NullablePrimitives in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.NullablePrimitives.pas',
  Trysil.Tests.FirebirdSQL.Time in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Time.pas',
  Trysil.Tests.FirebirdSQL.Dataset.Types in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Dataset.Types.pas',
  Trysil.Tests.FirebirdSQL.NullablePrimitivesJSon in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.NullablePrimitivesJSon.pas',
  Trysil.Tests.FirebirdSQL.Register in 'FirebirdSQL\Trysil.Tests.FirebirdSQL.Register.pas',
  Trysil.Tests.InterBase.Connection in 'InterBase\Trysil.Tests.InterBase.Connection.pas',
  Trysil.Tests.InterBase.Crud in 'InterBase\Trysil.Tests.InterBase.Crud.pas',
  Trysil.Tests.InterBase.ChangeTracking in 'InterBase\Trysil.Tests.InterBase.ChangeTracking.pas',
  Trysil.Tests.InterBase.IdentityMap in 'InterBase\Trysil.Tests.InterBase.IdentityMap.pas',
  Trysil.Tests.InterBase.Validation in 'InterBase\Trysil.Tests.InterBase.Validation.pas',
  Trysil.Tests.InterBase.Join in 'InterBase\Trysil.Tests.InterBase.Join.pas',
  Trysil.Tests.InterBase.Session in 'InterBase\Trysil.Tests.InterBase.Session.pas',
  Trysil.Tests.InterBase.Transaction in 'InterBase\Trysil.Tests.InterBase.Transaction.pas',
  Trysil.Tests.InterBase.Lazy in 'InterBase\Trysil.Tests.InterBase.Lazy.pas',
  Trysil.Tests.InterBase.Events in 'InterBase\Trysil.Tests.InterBase.Events.pas',
  Trysil.Tests.InterBase.Relation in 'InterBase\Trysil.Tests.InterBase.Relation.pas',
  Trysil.Tests.InterBase.ContextApi in 'InterBase\Trysil.Tests.InterBase.ContextApi.pas',
  Trysil.Tests.InterBase.UpdateMode in 'InterBase\Trysil.Tests.InterBase.UpdateMode.pas',
  Trysil.Tests.InterBase.JSon in 'InterBase\Trysil.Tests.InterBase.JSon.pas',
  Trysil.Tests.InterBase.HttpEntity in 'InterBase\Trysil.Tests.InterBase.HttpEntity.pas',
  Trysil.Tests.InterBase.AllTypes in 'InterBase\Trysil.Tests.InterBase.AllTypes.pas',
  Trysil.Tests.InterBase.AllTypesJSon in 'InterBase\Trysil.Tests.InterBase.AllTypesJSon.pas',
  Trysil.Tests.InterBase.NullablePrimitives in 'InterBase\Trysil.Tests.InterBase.NullablePrimitives.pas',
  Trysil.Tests.InterBase.Time in 'InterBase\Trysil.Tests.InterBase.Time.pas',
  Trysil.Tests.InterBase.Dataset.Types in 'InterBase\Trysil.Tests.InterBase.Dataset.Types.pas',
  Trysil.Tests.InterBase.NullablePrimitivesJSon in 'InterBase\Trysil.Tests.InterBase.NullablePrimitivesJSon.pas',
  Trysil.Tests.InterBase.Register in 'InterBase\Trysil.Tests.InterBase.Register.pas',
  Trysil.Tests.MariaDB.Connection in 'MariaDB\Trysil.Tests.MariaDB.Connection.pas',
  Trysil.Tests.MariaDB.Crud in 'MariaDB\Trysil.Tests.MariaDB.Crud.pas',
  Trysil.Tests.MariaDB.ChangeTracking in 'MariaDB\Trysil.Tests.MariaDB.ChangeTracking.pas',
  Trysil.Tests.MariaDB.IdentityMap in 'MariaDB\Trysil.Tests.MariaDB.IdentityMap.pas',
  Trysil.Tests.MariaDB.Validation in 'MariaDB\Trysil.Tests.MariaDB.Validation.pas',
  Trysil.Tests.MariaDB.Join in 'MariaDB\Trysil.Tests.MariaDB.Join.pas',
  Trysil.Tests.MariaDB.Session in 'MariaDB\Trysil.Tests.MariaDB.Session.pas',
  Trysil.Tests.MariaDB.Transaction in 'MariaDB\Trysil.Tests.MariaDB.Transaction.pas',
  Trysil.Tests.MariaDB.Lazy in 'MariaDB\Trysil.Tests.MariaDB.Lazy.pas',
  Trysil.Tests.MariaDB.Events in 'MariaDB\Trysil.Tests.MariaDB.Events.pas',
  Trysil.Tests.MariaDB.Relation in 'MariaDB\Trysil.Tests.MariaDB.Relation.pas',
  Trysil.Tests.MariaDB.ContextApi in 'MariaDB\Trysil.Tests.MariaDB.ContextApi.pas',
  Trysil.Tests.MariaDB.UpdateMode in 'MariaDB\Trysil.Tests.MariaDB.UpdateMode.pas',
  Trysil.Tests.MariaDB.JSon in 'MariaDB\Trysil.Tests.MariaDB.JSon.pas',
  Trysil.Tests.MariaDB.HttpEntity in 'MariaDB\Trysil.Tests.MariaDB.HttpEntity.pas',
  Trysil.Tests.MariaDB.AllTypes in 'MariaDB\Trysil.Tests.MariaDB.AllTypes.pas',
  Trysil.Tests.MariaDB.AllTypesJSon in 'MariaDB\Trysil.Tests.MariaDB.AllTypesJSon.pas',
  Trysil.Tests.MariaDB.NullablePrimitives in 'MariaDB\Trysil.Tests.MariaDB.NullablePrimitives.pas',
  Trysil.Tests.MariaDB.Time in 'MariaDB\Trysil.Tests.MariaDB.Time.pas',
  Trysil.Tests.MariaDB.Dataset.Types in 'MariaDB\Trysil.Tests.MariaDB.Dataset.Types.pas',
  Trysil.Tests.MariaDB.NullablePrimitivesJSon in 'MariaDB\Trysil.Tests.MariaDB.NullablePrimitivesJSon.pas',
  Trysil.Tests.MariaDB.Register in 'MariaDB\Trysil.Tests.MariaDB.Register.pas',
  Trysil.Tests.Oracle.Connection in 'Oracle\Trysil.Tests.Oracle.Connection.pas',
  Trysil.Tests.Oracle.Crud in 'Oracle\Trysil.Tests.Oracle.Crud.pas',
  Trysil.Tests.Oracle.ChangeTracking in 'Oracle\Trysil.Tests.Oracle.ChangeTracking.pas',
  Trysil.Tests.Oracle.IdentityMap in 'Oracle\Trysil.Tests.Oracle.IdentityMap.pas',
  Trysil.Tests.Oracle.SqlSyntax in 'Oracle\Trysil.Tests.Oracle.SqlSyntax.pas',
  Trysil.Tests.Oracle.Validation in 'Oracle\Trysil.Tests.Oracle.Validation.pas',
  Trysil.Tests.Oracle.Join in 'Oracle\Trysil.Tests.Oracle.Join.pas',
  Trysil.Tests.Oracle.Session in 'Oracle\Trysil.Tests.Oracle.Session.pas',
  Trysil.Tests.Oracle.Transaction in 'Oracle\Trysil.Tests.Oracle.Transaction.pas',
  Trysil.Tests.Oracle.Lazy in 'Oracle\Trysil.Tests.Oracle.Lazy.pas',
  Trysil.Tests.Oracle.Events in 'Oracle\Trysil.Tests.Oracle.Events.pas',
  Trysil.Tests.Oracle.Relation in 'Oracle\Trysil.Tests.Oracle.Relation.pas',
  Trysil.Tests.Oracle.ContextApi in 'Oracle\Trysil.Tests.Oracle.ContextApi.pas',
  Trysil.Tests.Oracle.UpdateMode in 'Oracle\Trysil.Tests.Oracle.UpdateMode.pas',
  Trysil.Tests.Oracle.JSon in 'Oracle\Trysil.Tests.Oracle.JSon.pas',
  Trysil.Tests.Oracle.HttpEntity in 'Oracle\Trysil.Tests.Oracle.HttpEntity.pas',
  Trysil.Tests.Oracle.AllTypes in 'Oracle\Trysil.Tests.Oracle.AllTypes.pas',
  Trysil.Tests.Oracle.AllTypesJSon in 'Oracle\Trysil.Tests.Oracle.AllTypesJSon.pas',
  Trysil.Tests.Oracle.NullablePrimitives in 'Oracle\Trysil.Tests.Oracle.NullablePrimitives.pas',
  Trysil.Tests.Oracle.Time in 'Oracle\Trysil.Tests.Oracle.Time.pas',
  Trysil.Tests.Oracle.Dataset.Types in 'Oracle\Trysil.Tests.Oracle.Dataset.Types.pas',
  Trysil.Tests.Oracle.NullablePrimitivesJSon in 'Oracle\Trysil.Tests.Oracle.NullablePrimitivesJSon.pas',
  Trysil.Tests.Oracle.Register in 'Oracle\Trysil.Tests.Oracle.Register.pas';

function IsUnattended: Boolean;
begin
  result := FindCmdLineSwitch('ci', True) or
    (not GetEnvironmentVariable('CI').IsEmpty);
end;

procedure SafeRun(const AName: String; const AAction: TProc);
begin
  try
    AAction();
  except
    on E: Exception do
      Writeln(Format('%s: %s: %s', [AName, E.ClassName, E.Message]));
  end;
end;

procedure RegisterDatabases;
begin
  SafeRun('SQLite',
    procedure begin TTSQLiteTestRegister.Register end);
  SafeRun('PostgreSQL',
    procedure begin TTPostgreSQLTestRegister.Register end);
  SafeRun('SqlServer',
    procedure begin TTSqlServerTestRegister.Register end);
  SafeRun('FirebirdSQL',
    procedure begin TTFirebirdSQLTestRegister.Register end);
  SafeRun('InterBase',
    procedure begin TTInterBaseTestRegister.Register end);
  SafeRun('MariaDB',
    procedure begin TTMariaDBTestRegister.Register end);
  SafeRun('Oracle',
    procedure begin TTOracleTestRegister.Register end);
end;

procedure UnregisterDatabases;
begin
  SafeRun('SQLite',
    procedure begin TTSQLiteTestRegister.Unregister end);
  SafeRun('PostgreSQL',
    procedure begin TTPostgreSQLTestRegister.Unregister end);
  SafeRun('SqlServer',
    procedure begin TTSqlServerTestRegister.Unregister end);
  SafeRun('FirebirdSQL',
    procedure begin TTFirebirdSQLTestRegister.Unregister end);
  SafeRun('InterBase',
    procedure begin TTInterBaseTestRegister.Unregister end);
  SafeRun('MariaDB',
    procedure begin TTMariaDBTestRegister.Unregister end);
  SafeRun('Oracle',
    procedure begin TTOracleTestRegister.Unregister end);
end;

var
  LRunner: ITestRunner;
  LResults: IRunResults;
  LConsoleLogger: ITestLogger;
  LNUnitLogger: ITestLogger;
begin
  ReportMemoryLeaksOnShutdown := True;
  TTTestConfig.PrintConfig;
  try
    TDUnitX.CheckCommandLine;
    LRunner := TDUnitX.CreateRunner;
    LRunner.UseRTTI := False;
    LRunner.FailsOnNoAsserts := False;

    LConsoleLogger := TDUnitXConsoleLogger.Create(True);
    LRunner.AddLogger(LConsoleLogger);

    LNUnitLogger := TDUnitXXMLNUnitFileLogger.Create(
      TDUnitX.Options.XMLOutputFile);
    LRunner.AddLogger(LNUnitLogger);

    RegisterDatabases;
    try
      LResults := LRunner.Execute;
      if not LResults.AllPassed then
        System.ExitCode := EXIT_ERRORS;
    finally
      UnregisterDatabases;
    end;

    if not IsUnattended then
    begin
      Write('Done.. press <Enter> key to quit.');
      ReadLn;
    end;
  except
    on E: Exception do
      Writeln(Format('%s: %s', [E.ClassName, E.Message]));
  end;
end.
