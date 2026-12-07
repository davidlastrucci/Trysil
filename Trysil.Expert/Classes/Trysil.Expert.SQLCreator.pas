(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.SQLCreator;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,

  Trysil.Expert.Consts,
  Trysil.Expert.Classes,
  Trysil.Expert.Model,
  Trysil.Expert.SourceWriter;

type

{ TTIndex }

  TTIndex = record
  strict private
    FTableName: String;
    FName: String;
    FColumnNames: TArray<String>;
    FUnique: Boolean;
    FDeclared: Boolean;

    function GetColumnName: String;
  public
    constructor Create(
      const ATableName: String; const AColumnName: String); overload;
    constructor Create(
      const ATableName: String;
      const AName: String;
      const AColumnNames: TArray<String>;
      const AUnique: Boolean); overload;

    function ColumnList: String;

    property TableName: String read FTableName;
    property Name: String read FName;
    property ColumnName: String read GetColumnName;
    property ColumnNames: TArray<String> read FColumnNames;
    property Unique: Boolean read FUnique;
    property Declared: Boolean read FDeclared;
  end;

{ TTAbstractSQLCreator }

  TTAbstractSQLCreator = class abstract
  strict private
    FIndexes: TList<TTIndex>;

    function HasIndex(
      const ATableName: String; const AColumnName: String): Boolean;
    procedure AddIndex(
      const ATableName: String; const AColumnName: String);
    procedure AddDeclaredIndexes(const AEntity: TTEntity);
    function IndexColumns(
      const AIndex: TTEntityIndex): TArray<String>;
    procedure AddCreateTable(
      const ASource: TTSourceWriter; const AEntity: TTEntity);
    procedure AddColumns(
      const ASource: TTSourceWriter; const AEntity: TTEntity);
    procedure AddPrimaryKey(
      const ASource: TTSourceWriter; const AEntity: TTEntity);
    function GetNull(
      const AColumn: TTAbstractColumn): String;
  strict protected
    procedure AddCreateSequence(
      const ASource: TTSourceWriter;
      const AEntity: TTEntity); virtual; abstract;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; virtual; abstract;
    function GetPrimaryKeySyntax(
      const AColumnName: String;
      const AEntity: TTEntity): String; virtual; abstract;
    function GetAddColumnSyntax(
      const AColumnName: String;
      const AType: String;
      const ANull: String): String; virtual;
  public
    constructor Create;
    destructor Destroy; override;

    procedure CreateSQL(
      const ASource: TTSourceWriter; const AEntity: TTEntity);
    procedure CreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity);
    procedure AddColumn(
      const ASource: TTSourceWriter;
      const AEntity: TTEntity;
      const AColumn: TTAbstractColumn);
    procedure CollectIndexes(const AEntity: TTEntity);
    function CoveringIndexName(const AIndex: TTIndex): String;
    function IsCovered(const AIndex: TTIndex): Boolean;
    function GetDropIndexSyntax(
      const ATableName: String;
      const AIndexName: String): String; virtual;
    procedure CreateIndex(
      const ASource: TTSourceWriter; const AIndex: TTIndex);
    procedure CreateIndexes(const ASource: TTSourceWriter);

    function ColumnType(const AColumn: TTAbstractColumn): String;
    function IsRequired(const AColumn: TTAbstractColumn): Boolean;

    property Indexes: TList<TTIndex> read FIndexes;
  end;

{ TTAbstractSQLCreatorClass }

  TTAbstractSQLCreatorClass = class of TTAbstractSQLCreator;

{ TTFirebirdSQLCreator }

  TTFirebirdSQLCreator = class(TTAbstractSQLCreator)
  strict protected
    procedure AddCreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  end;

{ TTInterBaseCreator }

  TTInterBaseCreator = class(TTAbstractSQLCreator)
  strict protected
    procedure AddCreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  end;

{ TTMariaDBCreator }

  TTMariaDBCreator = class(TTAbstractSQLCreator)
  strict protected
    function GetAddColumnSyntax(
      const AColumnName: String;
      const AType: String;
      const ANull: String): String; override;
    procedure AddCreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  public
    function GetDropIndexSyntax(
      const ATableName: String;
      const AIndexName: String): String; override;
  end;

{ TTOracleCreator }

  TTOracleCreator = class(TTAbstractSQLCreator)
  strict protected
    function GetAddColumnSyntax(
      const AColumnName: String;
      const AType: String;
      const ANull: String): String; override;
    procedure AddCreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  end;

{ TTPostgreSQLCreator }

  TTPostgreSQLCreator = class(TTAbstractSQLCreator)
  strict protected
    function GetAddColumnSyntax(
      const AColumnName: String;
      const AType: String;
      const ANull: String): String; override;
    procedure
      AddCreateSequence(
        const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  end;

{ TTSQLiteCreator }

  TTSQLiteCreator = class(TTAbstractSQLCreator)
  strict protected
    function GetAddColumnSyntax(
      const AColumnName: String;
      const AType: String;
      const ANull: String): String; override;
    procedure
      AddCreateSequence(const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  end;

{ TTMSSQLCreator }

  TTMSSQLCreator = class(TTAbstractSQLCreator)
  strict protected
    procedure AddCreateSequence(
      const ASource: TTSourceWriter; const AEntity: TTEntity); override;

    function GetType(
      const ADatatype: TTDataType;
      const ASize: Integer): String; override;
    function GetPrimaryKeySyntax(
      const AColumnName: String; const AEntity: TTEntity): String; override;
  public
    function GetDropIndexSyntax(
      const ATableName: String;
      const AIndexName: String): String; override;
  end;

{ TTSQLCreatorType }

  TTSQLCreatorType = (
    ctFirebird,
    ctInterBase,
    ctMariaDB,
    ctOracle,
    ctPostgreSQL,
    ctMSSQL,
    ctSQLite);

{ TTSQLCreator }

  TTSQLCreator = class
  strict private
    FCreatorType: TTSQLCreatorType;
    FSource: TTSourceWriter;
  public
    class function CreatorClass(
      const ACreatorType: TTSQLCreatorType): TTAbstractSQLCreatorClass;

    constructor Create(const ACreatorType: TTSQLCreatorType);
    destructor Destroy; override;

    procedure CreateEntities(const AEntities: TList<TTEntity>);

    function ToString: String; override;
  end;

implementation

{ TTIndex }

constructor TTIndex.Create(
  const ATableName: String; const AColumnName: String);
begin
  FTableName := ATableName;
  FName := Format('IDX_%s_%s', [ATableName, AColumnName]);
  FColumnNames := [AColumnName];
  FUnique := False;
  FDeclared := False;
end;

constructor TTIndex.Create(
  const ATableName: String;
  const AName: String;
  const AColumnNames: TArray<String>;
  const AUnique: Boolean);
begin
  FTableName := ATableName;
  FName := AName;
  FColumnNames := AColumnNames;
  FUnique := AUnique;
  FDeclared := True;
end;

function TTIndex.GetColumnName: String;
begin
  result := FColumnNames[0];
end;

function TTIndex.ColumnList: String;
begin
  result := String.Join(', ', FColumnNames);
end;

{ TTAbstractSQLCreator }

constructor TTAbstractSQLCreator.Create;
begin
  inherited Create;
  FIndexes := TList<TTIndex>.Create;
end;

destructor TTAbstractSQLCreator.Destroy;
begin
  FIndexes.Free;
  inherited Destroy;
end;

procedure TTAbstractSQLCreator.CreateSQL(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  AddCreateSequence(ASource, AEntity);
  AddCreateTable(ASource, AEntity);
end;

procedure TTAbstractSQLCreator.CreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  AddCreateSequence(ASource, AEntity);
end;

procedure TTAbstractSQLCreator.AddColumn(
  const ASource: TTSourceWriter;
  const AEntity: TTEntity;
  const AColumn: TTAbstractColumn);
var
  LNull: String;
begin
  LNull := 'NULL';
  if not IsRequired(AColumn) then
    LNull := GetNull(AColumn);
  ASource.Append('ALTER TABLE %s %s;', [
    AEntity.TableName,
    GetAddColumnSyntax(AColumn.ColumnName, ColumnType(AColumn), LNull)]);
  if IsRequired(AColumn) then
    ASource.Append(
      '-- %0:s.%1:s is required: fill it, then make it NOT NULL', [
      AEntity.TableName, AColumn.ColumnName]);
end;

function TTAbstractSQLCreator.GetAddColumnSyntax(
  const AColumnName: String;
  const AType: String;
  const ANull: String): String;
begin
  result := Format('ADD %s %s %s', [AColumnName, AType, ANull]);
end;

function TTAbstractSQLCreator.HasIndex(
  const ATableName: String; const AColumnName: String): Boolean;
var
  LIndex: TTIndex;
begin
  result := False;
  for LIndex in FIndexes do
    if (not LIndex.Declared) and
      SameText(LIndex.TableName, ATableName) and
      SameText(LIndex.ColumnName, AColumnName) then
      result := True;
end;

procedure TTAbstractSQLCreator.AddIndex(
  const ATableName: String; const AColumnName: String);
begin
  if not HasIndex(ATableName, AColumnName) then
    FIndexes.Add(TTIndex.Create(ATableName, AColumnName));
end;

procedure TTAbstractSQLCreator.CollectIndexes(const AEntity: TTEntity);
var
  LColumn: TTAbstractColumn;
begin
  for LColumn in AEntity.Columns.Columns do
    if LColumn is TTLazyListColumn then
      AddIndex(TTLazyListColumn(LColumn).TableName, LColumn.ColumnName)
    else if LColumn is TTLazyColumn then
      AddIndex(AEntity.TableName, LColumn.ColumnName);
  AddDeclaredIndexes(AEntity);
end;

procedure TTAbstractSQLCreator.AddDeclaredIndexes(const AEntity: TTEntity);
var
  LIndex: TTEntityIndex;
begin
  for LIndex in AEntity.Indexes.Indexes do
    if LIndex.Columns.Count > 0 then
      FIndexes.Add(
        TTIndex.Create(
          AEntity.TableName,
          LIndex.IndexName(AEntity.TableName),
          IndexColumns(LIndex),
          LIndex.Unique));
end;

function TTAbstractSQLCreator.IndexColumns(
  const AIndex: TTEntityIndex): TArray<String>;
var
  LColumn: TTAbstractColumn;
begin
  result := [];
  for LColumn in AIndex.Columns do
    result := result + [LColumn.ColumnName];
end;

function TTAbstractSQLCreator.CoveringIndexName(
  const AIndex: TTIndex): String;
var
  LIndex: TTIndex;
begin
  result := String.Empty;
  if not AIndex.Declared then
    for LIndex in FIndexes do
      if LIndex.Declared and
        SameText(LIndex.TableName, AIndex.TableName) and
        SameText(LIndex.ColumnName, AIndex.ColumnName) then
        result := LIndex.Name;
end;

function TTAbstractSQLCreator.IsCovered(const AIndex: TTIndex): Boolean;
begin
  result := not CoveringIndexName(AIndex).IsEmpty;
end;

function TTAbstractSQLCreator.GetDropIndexSyntax(
  const ATableName: String; const AIndexName: String): String;
begin
  result := Format('DROP INDEX %s;', [AIndexName]);
end;

procedure TTAbstractSQLCreator.CreateIndex(
  const ASource: TTSourceWriter; const AIndex: TTIndex);
const
  Kinds: array [Boolean] of String = ('INDEX', 'UNIQUE INDEX');
begin
  ASource.Append('CREATE %s %s ON %s (%s);', [
    Kinds[AIndex.Unique],
    AIndex.Name,
    AIndex.TableName,
    AIndex.ColumnList]);
end;

procedure TTAbstractSQLCreator.CreateIndexes(const ASource: TTSourceWriter);
var
  LIndex: TTIndex;
begin
  for LIndex in FIndexes do
    if not IsCovered(LIndex) then
      CreateIndex(ASource, LIndex);
end;

function TTAbstractSQLCreator.ColumnType(
  const AColumn: TTAbstractColumn): String;
begin
  if AColumn is TTColumn then
    result := GetType(TTColumn(AColumn).DataType, TTColumn(AColumn).Size)
  else
    result := GetType(TTDataType.dtInteger, 0);
end;

function TTAbstractSQLCreator.IsRequired(
  const AColumn: TTAbstractColumn): Boolean;
begin
  result := (AColumn is TTColumn) and
    (TTColumn(AColumn).DataType in [
      TTDataType.dtPrimaryKey, TTDataType.dtVersion]);
  if not result then
    result := AColumn.Required;
end;

function TTAbstractSQLCreator.GetNull(const AColumn: TTAbstractColumn): String;
var
  LColumn: TTColumn;
  LRequired: Boolean;
  LAllowEmpty: Boolean;
begin
  LRequired := IsRequired(AColumn);

  LAllowEmpty := False;
  if (not LRequired) and (AColumn is TTColumn) then
  begin
    LColumn := TTColumn(AColumn);
    LAllowEmpty := (LColumn.DataType = TTDataType.dtString) and LColumn.AllowEmpty;
  end;

  if LRequired then
    result := 'NOT NULL'
  else if LAllowEmpty then
    result := Format('NULL DEFAULT %s', [QuotedStr('')])
  else
    result := 'NULL';
end;

procedure TTAbstractSQLCreator.AddCreateTable(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE TABLE %s(', [AEntity.TableName]);
  AddColumns(ASource, AEntity);
  AddPrimaryKey(ASource, AEntity);
  ASource.Append(');');
  ASource.AppendLine;
end;

procedure TTAbstractSQLCreator.AddColumns(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
var
  LColumn: TTAbstractColumn;
begin
  for LColumn in AEntity.Columns.Columns do
    if not (LColumn is TTLazyListColumn) then
      ASource.Append('  %s %s %s,', [
        LColumn.ColumnName, ColumnType(LColumn), GetNull(LColumn)]);
end;

procedure TTAbstractSQLCreator.AddPrimaryKey(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
var
  LColumn: TTAbstractColumn;
begin
  for LColumn in AEntity.Columns.Columns do
    if (LColumn is TTColumn) and
      (TTColumn(LColumn).DataType = TTDataType.dtPrimaryKey) then
    begin
      ASource.Append('  %s', [GetPrimaryKeySyntax(LColumn.Name, AEntity)]);
      Break;
    end;
end;

{ TTFirebirdSQLCreator }

procedure TTFirebirdSQLCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE SEQUENCE %s;', [AEntity.SequenceName]);
  ASource.AppendLine;
end;

function TTFirebirdSQLCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'INTEGER';
    dtString:
      result := Format('VARCHAR(%d)', [ASize]);
    dtMemo:
      result := 'BLOB';
    dtSmallint:
      result := 'SMALLINT';
    dtInteger:
      result := 'INTEGER';
    dtLargeInteger:
      result := 'BIGINT';
    dtDouble:
      result := 'FLOAT';
    dtCurrency:
      result := 'DECIMAL(18,4)';
    dtBoolean:
      result := 'BOOLEAN';
    dtDateTime:
      result := 'TIMESTAMP';
    dtGuid:
      result := 'CHAR(16) CHARACTER SET OCTETS';
    dtBlob:
      result := 'BLOB';
    dtVersion:
      result := 'INTEGER';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTFirebirdSQLCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('CONSTRAINT PK_%s PRIMARY KEY (%s)', [
    AEntity.TableName, AColumnName]);
end;

{ TTInterBaseCreator }

procedure TTInterBaseCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE GENERATOR %s;', [AEntity.SequenceName]);
  ASource.AppendLine;
end;

function TTInterBaseCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'INTEGER';
    dtString:
      result := Format('VARCHAR(%d)', [ASize]);
    dtMemo:
      result := 'BLOB SUB_TYPE 1';
    dtSmallint:
      result := 'SMALLINT';
    dtInteger:
      result := 'INTEGER';
    dtLargeInteger:
      result := 'NUMERIC(18,0)';
    dtDouble:
      result := 'DOUBLE PRECISION';
    dtCurrency:
      result := 'DECIMAL(18,4)';
    dtBoolean:
      result := 'BOOLEAN';
    dtDateTime:
      result := 'TIMESTAMP';
    dtGuid:
      result := 'CHAR(16) CHARACTER SET OCTETS';
    dtBlob:
      result := 'BLOB SUB_TYPE 0';
    dtVersion:
      result := 'INTEGER';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTInterBaseCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('CONSTRAINT PK_%s PRIMARY KEY (%s)', [
    AEntity.TableName, AColumnName]);
end;

{ TTMariaDBCreator }

function TTMariaDBCreator.GetAddColumnSyntax(
  const AColumnName: String;
  const AType: String;
  const ANull: String): String;
begin
  result := Format('ADD COLUMN %s %s %s', [AColumnName, AType, ANull]);
end;

procedure TTMariaDBCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE SEQUENCE %s START WITH 1;', [AEntity.SequenceName]);
  ASource.AppendLine;
end;

function TTMariaDBCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'INT';
    dtString:
      result := Format('VARCHAR(%d)', [ASize]);
    dtMemo:
      result := 'TEXT';
    dtSmallint:
      result := 'SMALLINT';
    dtInteger:
      result := 'INT';
    dtLargeInteger:
      result := 'BIGINT';
    dtDouble:
      result := 'DECIMAL(18,4)';
    dtCurrency:
      result := 'DECIMAL(19,4)';
    dtBoolean:
      result := 'BOOLEAN';
    dtDateTime:
      result := 'DATETIME';
    dtGuid:
      result := 'CHAR(38)';
    dtBlob:
      result := 'BLOB';
    dtVersion:
      result := 'INT';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTMariaDBCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('PRIMARY KEY (%s)', [AColumnName]);
end;

function TTMariaDBCreator.GetDropIndexSyntax(
  const ATableName: String; const AIndexName: String): String;
begin
  result := Format('DROP INDEX %s ON %s;', [AIndexName, ATableName]);
end;

{ TTOracleCreator }

function TTOracleCreator.GetAddColumnSyntax(
  const AColumnName: String;
  const AType: String;
  const ANull: String): String;
begin
  result := Format('ADD (%s %s %s)', [AColumnName, AType, ANull]);
end;

procedure TTOracleCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE SEQUENCE %s START WITH 1;', [AEntity.SequenceName]);
  ASource.AppendLine;
end;

function TTOracleCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'NUMBER(9)';
    dtString:
      result := Format('VARCHAR2(%d)', [ASize]);
    dtMemo:
      result := 'CLOB';
    dtSmallint:
      result := 'NUMBER(5)';
    dtInteger:
      result := 'NUMBER(9)';
    dtLargeInteger:
      result := 'NUMBER(19)';
    dtDouble:
      result := 'NUMBER(18,4)';
    dtCurrency:
      result := 'NUMBER(19,4)';
    dtBoolean:
      result := 'NUMBER(1)';
    dtDateTime:
      result := 'TIMESTAMP';
    dtGuid:
      result := 'RAW(16)';
    dtBlob:
      result := 'BLOB';
    dtVersion:
      result := 'NUMBER(9)';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTOracleCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('PRIMARY KEY (%s)', [AColumnName]);
end;

{ TTPostgreSQLCreator }

function TTPostgreSQLCreator.GetAddColumnSyntax(
  const AColumnName: String;
  const AType: String;
  const ANull: String): String;
begin
  result := Format('ADD COLUMN %s %s %s', [AColumnName, AType, ANull]);
end;

procedure TTPostgreSQLCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE SEQUENCE %s START 1;', [AEntity.SequenceName]);
  ASource.AppendLine;
end;

function TTPostgreSQLCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'integer';
    dtString:
      result := Format('varchar(%d)', [ASize]);
    dtMemo:
      result := 'varchar';
    dtSmallint:
      result := 'smallint';
    dtInteger:
      result := 'integer';
    dtLargeInteger:
      result := 'bigint';
    dtDouble:
      result := 'decimal';
    dtCurrency:
      result := 'decimal(19,4)';
    dtBoolean:
      result := 'boolean';
    dtDateTime:
      result := 'timestamp';
    dtGuid:
      result := 'uuid';
    dtBlob:
      result := 'bytea';
    dtVersion:
      result := 'integer';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTPostgreSQLCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('PRIMARY KEY (%s)', [AColumnName]);
end;

{ TTSQLiteCreator }

function TTSQLiteCreator.GetAddColumnSyntax(
  const AColumnName: String;
  const AType: String;
  const ANull: String): String;
begin
  result := Format('ADD COLUMN %s %s %s', [AColumnName, AType, ANull]);
end;

procedure TTSQLiteCreator.AddCreateSequence;
begin
  // Do nothing
end;

function TTSQLiteCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'INT';
    dtString:
      result := Format('NVARCHAR(%d)', [ASize]);
    dtMemo:
      result := 'TEXT';
    dtSmallint:
      result := 'SMALLINT';
    dtInteger:
      result := 'INT';
    dtLargeInteger:
      result := 'BIGINT';
    dtDouble:
      result := 'DOUBLE';
    dtCurrency:
      result := 'DECIMAL(19,4)';
    dtBoolean:
      result := 'BOOLEAN';
    dtDateTime:
      result := 'DATETIME';
    dtGuid:
      result := 'GUID';
    dtBlob:
      result := 'BLOB';
    dtVersion:
      result := 'INT';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTSQLiteCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('PRIMARY KEY (%s)', [AColumnName]);
end;

{ TTMSSQLCreator }

procedure TTMSSQLCreator.AddCreateSequence(
  const ASource: TTSourceWriter; const AEntity: TTEntity);
begin
  ASource.Append('CREATE SEQUENCE %s', [AEntity.SequenceName]);
  ASource.Append('  AS int');
  ASource.Append('  START WITH 1');
  ASource.Append('  INCREMENT BY 1;');
  ASource.AppendLine;
end;

function TTMSSQLCreator.GetType(
  const ADatatype: TTDataType; const ASize: Integer): String;
begin
  case ADatatype of
    dtPrimaryKey:
      result := 'int';
    dtString:
      result := Format('nvarchar(%d)', [ASize]);
    dtMemo:
      result := 'nvarchar(max)';
    dtSmallint:
      result := 'smallint';
    dtInteger:
      result := 'int';
    dtLargeInteger:
      result := 'bigint';
    dtDouble:
      result := 'float';
    dtCurrency:
      result := 'decimal(19,4)';
    dtBoolean:
      result := 'bit';
    dtDateTime:
      result := 'datetime2';
    dtGuid:
      result := 'uniqueidentifier';
    dtBlob:
      result := 'varbinary(max)';
    dtVersion:
      result := 'int';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;
end;

function TTMSSQLCreator.GetPrimaryKeySyntax(
  const AColumnName: String; const AEntity: TTEntity): String;
begin
  result := Format('CONSTRAINT PK_%s PRIMARY KEY CLUSTERED (%s ASC)', [
    AEntity.TableName, AColumnName]);
end;

function TTMSSQLCreator.GetDropIndexSyntax(
  const ATableName: String; const AIndexName: String): String;
begin
  result := Format('DROP INDEX %s ON %s;', [AIndexName, ATableName]);
end;

{ TTSQLCreator }

constructor TTSQLCreator.Create(const ACreatorType: TTSQLCreatorType);
begin
  inherited Create;
  FCreatorType := ACreatorType;
  FSource := TTSourceWriter.Create;
end;

destructor TTSQLCreator.Destroy;
begin
  FSource.Free;
  inherited Destroy;
end;

class function TTSQLCreator.CreatorClass(
  const ACreatorType: TTSQLCreatorType): TTAbstractSQLCreatorClass;
const
  CreatorClasses: array [TTSQLCreatorType] of TTAbstractSQLCreatorClass = (
    TTFirebirdSQLCreator, TTInterBaseCreator, TTMariaDBCreator, TTOracleCreator,
    TTPostgreSQLCreator, TTMSSQLCreator, TTSQLiteCreator);
begin
  result := CreatorClasses[ACreatorType];
end;

procedure TTSQLCreator.CreateEntities(const AEntities: TList<TTEntity>);
var
  LCreator: TTAbstractSQLCreator;
  LEntity: TTEntity;
begin
  FSource.Clear;
  LCreator := CreatorClass(FCreatorType).Create;
  try
    for LEntity in AEntities do
    begin
      LCreator.CreateSQL(FSource, LEntity);
      LCreator.CollectIndexes(LEntity);
    end;
    LCreator.CreateIndexes(FSource);
  finally
    LCreator.Free;
  end;
end;

function TTSQLCreator.ToString: String;
begin
  result := FSource.ToString;
end;

end.
