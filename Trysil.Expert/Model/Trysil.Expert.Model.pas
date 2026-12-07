(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.Model;

interface

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.JSon,
  System.TypInfo,
  System.Generics.Collections,

  Trysil.Expert.Consts,
  Trysil.Expert.Classes;

type

{ ITEntities }

  ITEntities = interface
    ['{2026E425-5956-4637-B48C-BF9E8D754EEC}']
    function GetObjectName(const AID: String): String;
    function GetTableName(const AID: String): String;
  end;

{ ITEntity }

  ITEntity = interface
    ['{B03335F9-7CF2-49C7-A02D-B74ED0380301}']
    procedure MarkAsModified;
    procedure MarkAsDeleted;
  end;

{ TTAbstractColumn }

  TTAbstractColumn = class abstract
  strict private
    FEntity: ITEntity;

    FName: String;
    FColumnName: String;
    FRequired: Boolean;

    procedure SetName(const AValue: String);
    procedure SetColumnName(const AValue: String);
    procedure SetRequired(const AValue: Boolean);
  strict protected
    FEntities: ITEntities;

    procedure NotifyChanged;
    function GetColumnType: String; virtual; abstract;
  public
    constructor Create(const AEntities: ITEntities; const AEntity: ITEntity);

    procedure FromJSon(const AJSon: TJSonValue); virtual;
    procedure ToJSon(const AJSon: TJSonObject); virtual;

    property Name: String read FName write SetName;
    property ColumnName: String read FColumnName write SetColumnName;
    property Required: Boolean read FRequired write SetRequired;
    property ColumnType: String read GetColumnType;
  end;

{ TTDataType }

  TTDataType = (
    dtPrimaryKey,
    dtString,
    dtMemo,
    dtSmallint,
    dtInteger,
    dtLargeInteger,
    dtDouble,
    dtCurrency,
    dtBoolean,
    dtDateTime,
    dtGuid,
    dtBlob,
    dtVersion);

{ TTColumn }

  TTColumn = class(TTAbstractColumn)
  strict private
    FDataType: TTDataType;
    FSize: Integer;
    FAllowEmpty: Boolean;

    procedure SetDataType(const AValue: TTDataType);
    procedure SetSize(const AValue: Integer);
    procedure SetAllowEmpty(const AValue: Boolean);
  strict protected
    function GetColumnType: String; override;
  public
    function DataTypeToString: String;

    procedure FromJSon(const AJSon: TJSonValue); override;
    procedure ToJSon(const AJSon: TJSonObject); override;

    property DataType: TTDataType read FDataType write SetDataType;
    property Size: Integer read FSize write SetSize;
    property AllowEmpty: Boolean read FAllowEmpty write SetAllowEmpty;
  end;

{ TTObjectColumn }

  TTObjectColumn = class(TTAbstractColumn)
  strict private
    FDataType: String;

    procedure SetDataType(const AValue: String);
    function GetObjectID: String;
    function GetObjectName: String;
    function GetTableName: String;
  strict protected
    function GetColumnType: String; override;
  public
    procedure FromJSon(const AJSon: TJSonValue); override;
    procedure ToJSon(const AJSon: TJSonObject); override;

    property DataType: String read FDataType write SetDatatype;
    property ObjectName: String read GetObjectName;
    property TableName: String read GetTableName;
  end;

{ TTLazyColumn }

  TTLazyColumn = class(TTObjectColumn);

{ TTLazyListColumn }

  TTLazyListColumn = class(TTObjectColumn);

{ TTColumns }

  TTColumns = class
  strict private
    FEntities: ITEntities;
    FEntity: ITEntity;

    FColumns: TObjectList<TTAbstractColumn>;

    procedure NotifyChanged;
    function GetColumns: TList<TTAbstractColumn>;
    function IsFixed(const AColumn: TTAbstractColumn): Boolean;
    function CanExchange(const AIndex: Integer; const AOther: Integer): Boolean;
    procedure Exchange(const AIndex: Integer; const AOther: Integer);
  public
    constructor Create(const AEntities: ITEntities; const AEntity: ITEntity);
    destructor Destroy; override;

    procedure AddColumn(const AColumn: TTAbstractColumn);
    procedure DeleteColumn(const AColumn: TTAbstractColumn);
    function FindColumn(const AName: String): TTAbstractColumn;
    function CanMoveUp(const AColumn: TTAbstractColumn): Boolean;
    function CanMoveDown(const AColumn: TTAbstractColumn): Boolean;
    procedure MoveUp(const AColumn: TTAbstractColumn);
    procedure MoveDown(const AColumn: TTAbstractColumn);

    procedure FromJSon(const AJSon: TJSonArray);
    procedure ToJSon(const AJSon: TJSonArray);

    property Columns: TList<TTAbstractColumn> read GetColumns;
  end;

{ TTEntityIndex }

  TTEntityIndex = class
  strict private
    FEntity: ITEntity;

    FColumns: TList<TTAbstractColumn>;
    FUnique: Boolean;

    procedure NotifyChanged;
    function GetColumns: TList<TTAbstractColumn>;
    procedure SetUnique(const AValue: Boolean);
    function CanExchange(
      const AIndex: Integer; const AOther: Integer): Boolean;
    procedure Exchange(const AIndex: Integer; const AOther: Integer);
  public
    constructor Create(const AEntity: ITEntity);
    destructor Destroy; override;

    function IndexName(const ATableName: String): String;
    function Contains(const AColumn: TTAbstractColumn): Boolean;
    procedure AddColumn(const AColumn: TTAbstractColumn);
    procedure RemoveColumn(const AColumn: TTAbstractColumn);
    function CanMoveUp(const AColumn: TTAbstractColumn): Boolean;
    function CanMoveDown(const AColumn: TTAbstractColumn): Boolean;
    procedure MoveUp(const AColumn: TTAbstractColumn);
    procedure MoveDown(const AColumn: TTAbstractColumn);

    procedure FromJSon(const AJSon: TJSonValue; const AColumns: TTColumns);
    procedure ToJSon(const AJSon: TJSonObject);

    property Columns: TList<TTAbstractColumn> read GetColumns;
    property Unique: Boolean read FUnique write SetUnique;
  end;

{ TTEntityIndexes }

  TTEntityIndexes = class
  strict private
    FEntity: ITEntity;

    FIndexes: TObjectList<TTEntityIndex>;

    procedure NotifyChanged;
    function GetIndexes: TList<TTEntityIndex>;
  public
    constructor Create(const AEntity: ITEntity);
    destructor Destroy; override;

    function AddIndex: TTEntityIndex;
    procedure DeleteIndex(const AIndex: TTEntityIndex);
    function FindIndexUsing(const AColumn: TTAbstractColumn): TTEntityIndex;
    function FindUniqueIndexUsing(
      const AColumn: TTAbstractColumn): TTEntityIndex;

    procedure FromJSon(const AJSon: TJSonArray; const AColumns: TTColumns);
    procedure ToJSon(const AJSon: TJSonArray);

    property Indexes: TList<TTEntityIndex> read GetIndexes;
  end;

{ TTEntityStatus }

  TTEntityStatus = (
    esUnmodified,
    esModified,
    esDeleted);

{ TNoRefCountObject }

{$IF CompilerVersion < 35}

  TNoRefCountObject = class(TObject, IInterface)
  protected
    function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
    function _AddRef: Integer; stdcall;
    function _Release: Integer; stdcall;
  end;

{$ENDIF}

{ TTEntity }

  TTEntity = class(TNoRefCountObject, ITEntity)
  strict private
    FEntityStatus: TTEntityStatus;

    FID: String;
    FName: String;
    FTableName: String;
    FSequenceName: String;
    FColumns: TTColumns;
    FIndexes: TTEntityIndexes;

    procedure FromJSon(const AJSon: TJSonValue);
    procedure ToJSon(const AJSon: TJSonObject);
    procedure ColumnsToJSon(const AJSon: TJSonObject);
    procedure IndexesToJSon(const AJSon: TJSonObject);

    function GetNewID: String;
    procedure SetName(const AValue: String);
    procedure SetTableName(const AValue: String);
    procedure SetSequenceName(const AValue: String);

    // ITEntity
    procedure MarkAsModified;
    procedure MarkAsDeleted;
  public
    constructor Create(const AEntities: ITEntities);
    destructor Destroy; override;

    procedure Delete;

    procedure LoadFromFile(const AFileName: String);
    procedure SaveToFile(const AFileName: String);

    property EntityStatus: TTEntityStatus read FEntityStatus;

    property ID: String read FID;
    property Name: String read FName write SetName;
    property TableName: String read FTableName write SetTableName;
    property SequenceName: String read FSequenceName write SetSequenceName;
    property Columns: TTColumns read FColumns;
    property Indexes: TTEntityIndexes read FIndexes;
  end;

{ TTRelation }

  TTRelation = record
  strict private
    FTableName: String;
    FColumnName: String;
    FCascade: Boolean;
  public
    constructor Create(
      const ATableName: String;
      const AColumnName: String;
      const ACascade: Boolean);

    property TableName: String read FTableName;
    property ColumnName: String read FColumnName;
    property Cascade: Boolean read FCascade;
  end;

{ TTEntities }

  TTEntities = class(TNoRefCountObject, ITEntities)
  strict private
    FEntities: TObjectList<TTEntity>;
    FEntityUses: TObjectDictionary<TTEntity, TList<TTEntity>>;
    FEntityRelations: TObjectDictionary<TTEntity, TList<TTRelation>>;

    procedure AddEntityUses(const AEntity: TTEntity);
    procedure AddEntityRelations(const AEntity: TTEntity);

    function GetEntities: TList<TTEntity>;
    function GetEntityUses(const AEntity: TTEntity): TList<TTEntity>;
    function GetEntityRelations(
      const AEntity: TTEntity): TList<TTRelation>;
    function SearchEntityByName(const AName: String): TTEntity;

    // ITEntities
    function GetObjectName(const AID: String): String;
    function GetTableName(const AID: String): String;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AddEntity(const AEntity: TTEntity);
    procedure DeleteEntity(const AEntity: TTEntity);

    procedure CalculateUsesAndRelations;

    procedure LoadFromDirectory(const APath: String);
    procedure SaveToDirectory(const APath: String);

    property Entities: TList<TTEntity> read GetEntities;
    property EntityUses[const AEntity: TTEntity]: TList<TTEntity>
      read GetEntityUses;
    property EntityRelations[const AEntity: TTEntity]: TList<TTRelation>
      read GetEntityRelations;
  end;

implementation

{ TTAbstractColumn }

constructor TTAbstractColumn.Create(
  const AEntities: ITEntities; const AEntity: ITEntity);
begin
  inherited Create;
  FEntities := AEntities;
  FEntity := AEntity;
end;

procedure TTAbstractColumn.NotifyChanged;
begin
  FEntity.MarkAsModified;
end;

procedure TTAbstractColumn.SetName(const AValue: String);
begin
  if not FName.Equals(AValue) then
  begin
    FName := AValue;
    NotifyChanged;
  end;
end;

procedure TTAbstractColumn.SetColumnName(const AValue: String);
begin
  if not FColumnName.Equals(AValue) then
  begin
    FColumnName := AValue;
    NotifyChanged;
  end;
end;

procedure TTAbstractColumn.SetRequired(const AValue: Boolean);
begin
  if FRequired <> AValue then
  begin
    FRequired := AValue;
    NotifyChanged;
  end;
end;

procedure TTAbstractColumn.FromJSon(const AJSon: TJSonValue);
begin
  FName := AJSon.GetValue<String>('name', String.Empty);
  FColumnName := AJSon.GetValue<String>('columnName', String.Empty);
  FRequired := AJSon.GetValue<Boolean>('required', false);
end;

procedure TTAbstractColumn.ToJSon(const AJSon: TJSonObject);
begin
  AJSon.AddPair('name', FName);
  AJSon.AddPair('columnName', FColumnName);
  if FRequired then
    AJSon.AddPair('required', TJSonBool.Create(FRequired));
end;

{ TTColumn }

function TTColumn.DataTypeToString: String;
begin
  result := GetEnumName(TypeInfo(TTDataType), Ord(FDataType)).Substring(2);
end;

procedure TTColumn.SetDataType(const AValue: TTDataType);
begin
  if FDataType <> AValue then
  begin
    FDataType := AValue;
    NotifyChanged;
  end;
end;

procedure TTColumn.SetSize(const AValue: Integer);
begin
  if FSize <> AValue then
  begin
    FSize := AValue;
    NotifyChanged;
  end;
end;

procedure TTColumn.SetAllowEmpty(const AValue: Boolean);
begin
  if FAllowEmpty <> AValue then
  begin
    FAllowEmpty := AValue;
    NotifyChanged;
  end;
end;

function TTColumn.GetColumnType: String;
begin
  case FDataType of
    TTDataType.dtPrimaryKey:
      result := 'TTPrimaryKey';

    TTDataType.dtString,
    TTDataType.dtMemo:
      result := 'String';

    TTDataType.dtSmallint:
      result := 'Smallint';

    TTDataType.dtInteger:
      result := 'Integer';

    TTDataType.dtLargeInteger:
      result := 'Int64';

    TTDataType.dtDouble:
      result := 'Double';

    TTDataType.dtCurrency:
      result := 'Currency';

    TTDataType.dtBoolean:
      result := 'Boolean';

    TTDataType.dtDateTime:
      result := 'TDateTime';

    TTDataType.dtGuid:
      result := 'TGuid';

    TTDataType.dtBlob:
      result := 'TBytes';

    TTDataType.dtVersion:
      result := 'TTVersion';

    else
      raise ETExpertException.Create(SInvalidColumnType);
  end;

  if (not Required) and
    (not (FDataType in [TTDataType.dtPrimaryKey, TTDataType.dtVersion])) and
    (not ((FDataType = TTDataType.dtString) and FAllowEmpty)) then
    result := Format('TTNullable<%s>', [result]);
end;

procedure TTColumn.FromJSon(const AJSon: TJSonValue);
begin
  inherited FromJSon(AJSon);
  FDataType := TTDataType(
    GetEnumValue(
      TypeInfo(TTDataType),
      Format('dt%s', [AJSon.GetValue<String>('type', String.Empty)])));
  FSize := AJSon.GetValue<Integer>('size', 0);
  FAllowEmpty := AJSon.GetValue<Boolean>('allowEmpty', false);
end;

procedure TTColumn.ToJSon(const AJSon: TJSonObject);
begin
  inherited ToJSon(AJSon);
  AJSon.AddPair('type',DataTypeToString);
  if FSize <> 0 then
    AJSon.AddPair('size', TJSonNumber.Create(FSize));
  if FAllowEmpty then
    AJSon.AddPair('allowEmpty', TJSonBool.Create(FAllowEmpty));
end;

{ TTObjectColumn }

function TTObjectColumn.GetColumnType: String;
begin
  result := FDataType;
end;

function TTObjectColumn.GetObjectID: String;
var
  LIndex: Integer;
  LResult: String;
begin
  result := String.Empty;
  LIndex := FDataType.IndexOf('{');
  if LIndex >= 0  then
  begin
    LResult := FDataType.Substring(LIndex + 1);
    LIndex := LResult.IndexOf('}');
    if LIndex >= 0 then
      result := LResult.Substring(0, LIndex);
  end;
end;

function TTObjectColumn.GetObjectName: String;
var
  LID: String;
begin
  result := String.Empty;
  LID := GetObjectID;
  if not LID.IsEmpty then
    result := FEntities.GetObjectName(LID);
end;

function TTObjectColumn.GetTableName: String;
var
  LID: String;
begin
  result := String.Empty;
  LID := GetObjectID;
  if not LID.IsEmpty then
    result := FEntities.GetTableName(LID);
end;

procedure TTObjectColumn.SetDataType(const AValue: String);
begin
  if not FDataType.Equals(AValue) then
  begin
    FDataType := AValue;
    NotifyChanged;
  end;
end;

procedure TTObjectColumn.FromJSon(const AJSon: TJSonValue);
begin
  inherited FromJSon(AJSon);
  FDataType := AJSon.GetValue<String>('type', String.Empty);
end;

procedure TTObjectColumn.ToJSon(const AJSon: TJSonObject);
begin
  inherited ToJSon(AJSon);
  AJSon.AddPair('type', FDataType);
end;

{ TTColumns }

constructor TTColumns.Create(
  const AEntities: ITEntities; const AEntity: ITEntity);
begin
  inherited Create;
  FEntities := AEntities;
  FEntity := AEntity;
  FColumns := TObjectList<TTAbstractColumn>.Create(True);
end;

destructor TTColumns.Destroy;
begin
  FColumns.Free;
  inherited Destroy;
end;

function TTColumns.GetColumns: TList<TTAbstractColumn>;
begin
  result := FColumns;
end;

procedure TTColumns.NotifyChanged;
begin
  FEntity.MarkAsModified;
end;

procedure TTColumns.AddColumn(const AColumn: TTAbstractColumn);
var
  LIndex: Integer;
begin
  LIndex := FColumns.Count - 1;
  if LIndex < 0 then
    FColumns.Add(AColumn)
  else
    FColumns.Insert(LIndex, AColumn);
  NotifyChanged;
end;

procedure TTColumns.DeleteColumn(const AColumn: TTAbstractColumn);
begin
  FColumns.Remove(AColumn);
  NotifyChanged;
end;

function TTColumns.FindColumn(const AName: String): TTAbstractColumn;
var
  LColumn: TTAbstractColumn;
begin
  result := nil;
  for LColumn in FColumns do
    if (not Assigned(result)) and
      (String.Compare(LColumn.Name, AName, True) = 0) then
      result := LColumn;
end;

function TTColumns.IsFixed(const AColumn: TTAbstractColumn): Boolean;
begin
  result := (AColumn is TTColumn) and
    (TTColumn(AColumn).DataType in [dtPrimaryKey, dtVersion]);
end;

function TTColumns.CanExchange(
  const AIndex: Integer; const AOther: Integer): Boolean;
begin
  result := (AIndex >= 0) and (AOther >= 0) and (AOther < FColumns.Count);
  if result then
    result := not IsFixed(FColumns[AIndex]) and
      not IsFixed(FColumns[AOther]);
end;

procedure TTColumns.Exchange(const AIndex: Integer; const AOther: Integer);
begin
  if CanExchange(AIndex, AOther) then
  begin
    FColumns.Exchange(AIndex, AOther);
    NotifyChanged;
  end;
end;

function TTColumns.CanMoveUp(const AColumn: TTAbstractColumn): Boolean;
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  result := CanExchange(LIndex, LIndex - 1);
end;

function TTColumns.CanMoveDown(const AColumn: TTAbstractColumn): Boolean;
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  result := CanExchange(LIndex, LIndex + 1);
end;

procedure TTColumns.MoveUp(const AColumn: TTAbstractColumn);
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  Exchange(LIndex, LIndex - 1);
end;

procedure TTColumns.MoveDown(const AColumn: TTAbstractColumn);
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  Exchange(LIndex, LIndex + 1);
end;

procedure TTColumns.FromJSon(const AJSon: TJSonArray);
var
  LValue: TJSonValue;
  LType: String;
  LColumn: TTAbstractColumn;
begin
  for LValue in AJSon do
  begin
    LType := LValue.GetValue<String>('type', String.Empty);
    LColumn := nil;
    try
      if LType.StartsWith('{') and LType.EndsWith('}[]') then
        LColumn := TTLazyListColumn.Create(FEntities, FEntity)
      else if LType.StartsWith('{') and LType.EndsWith('}') then
        LColumn := TTLazyColumn.Create(FEntities, FEntity)
      else
        LColumn := TTColumn.Create(FEntities, FEntity);
      LColumn.FromJSon(LValue);
      FColumns.Add(LColumn);
    except
      if Assigned(LColumn) then
        LColumn.Free;
      raise;
    end;
  end;
end;

procedure TTColumns.ToJSon(const AJSon: TJSonArray);
var
  LColumn: TTAbstractColumn;
  LObject: TJSonObject;
begin
  for LColumn in FColumns do
  begin
    LObject := TJSonObject.Create;
    try
      LColumn.ToJSon(LObject);
      AJSon.AddElement(LObject);
    except
      LObject.Free;
      raise;
    end;
  end;
end;

{ TTEntityIndex }

constructor TTEntityIndex.Create(const AEntity: ITEntity);
begin
  inherited Create;
  FEntity := AEntity;
  FColumns := TList<TTAbstractColumn>.Create;
  FUnique := False;
end;

destructor TTEntityIndex.Destroy;
begin
  FColumns.Free;
  inherited Destroy;
end;

procedure TTEntityIndex.NotifyChanged;
begin
  FEntity.MarkAsModified;
end;

function TTEntityIndex.GetColumns: TList<TTAbstractColumn>;
begin
  result := FColumns;
end;

procedure TTEntityIndex.SetUnique(const AValue: Boolean);
begin
  if FUnique <> AValue then
  begin
    FUnique := AValue;
    NotifyChanged;
  end;
end;

function TTEntityIndex.IndexName(const ATableName: String): String;
const
  Prefixes: array [Boolean] of String = ('IDX', 'UIDX');
var
  LColumn: TTAbstractColumn;
begin
  result := Format('%s_%s', [Prefixes[FUnique], ATableName]);
  for LColumn in FColumns do
    result := Format('%s_%s', [result, LColumn.ColumnName]);
end;

function TTEntityIndex.Contains(const AColumn: TTAbstractColumn): Boolean;
begin
  result := FColumns.Contains(AColumn);
end;

procedure TTEntityIndex.AddColumn(const AColumn: TTAbstractColumn);
begin
  if not FColumns.Contains(AColumn) then
  begin
    FColumns.Add(AColumn);
    NotifyChanged;
  end;
end;

procedure TTEntityIndex.RemoveColumn(const AColumn: TTAbstractColumn);
begin
  if FColumns.Remove(AColumn) >= 0 then
    NotifyChanged;
end;

function TTEntityIndex.CanExchange(
  const AIndex: Integer; const AOther: Integer): Boolean;
begin
  result := (AIndex >= 0) and (AOther >= 0) and (AOther < FColumns.Count);
end;

procedure TTEntityIndex.Exchange(const AIndex: Integer; const AOther: Integer);
begin
  if CanExchange(AIndex, AOther) then
  begin
    FColumns.Exchange(AIndex, AOther);
    NotifyChanged;
  end;
end;

function TTEntityIndex.CanMoveUp(const AColumn: TTAbstractColumn): Boolean;
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  result := CanExchange(LIndex, LIndex - 1);
end;

function TTEntityIndex.CanMoveDown(const AColumn: TTAbstractColumn): Boolean;
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  result := CanExchange(LIndex, LIndex + 1);
end;

procedure TTEntityIndex.MoveUp(const AColumn: TTAbstractColumn);
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  Exchange(LIndex, LIndex - 1);
end;

procedure TTEntityIndex.MoveDown(const AColumn: TTAbstractColumn);
var
  LIndex: Integer;
begin
  LIndex := FColumns.IndexOf(AColumn);
  Exchange(LIndex, LIndex + 1);
end;

procedure TTEntityIndex.FromJSon(
  const AJSon: TJSonValue; const AColumns: TTColumns);
var
  LValue: TJSonValue;
  LColumn: TTAbstractColumn;
begin
  FUnique := AJSon.GetValue<Boolean>('unique', False);
  for LValue in AJSon.GetValue<TJSonArray>('columns') do
  begin
    LColumn := AColumns.FindColumn(LValue.Value);
    if not Assigned(LColumn) then
      raise ETExpertException.CreateFmt(
        SIndexColumnNotFound, [LValue.Value]);
    FColumns.Add(LColumn);
  end;
end;

procedure TTEntityIndex.ToJSon(const AJSon: TJSonObject);
var
  LArray: TJSonArray;
  LColumn: TTAbstractColumn;
begin
  LArray := TJSonArray.Create;
  try
    for LColumn in FColumns do
      LArray.Add(LColumn.Name);
    AJSon.AddPair('columns', LArray);
  except
    LArray.Free;
    raise;
  end;
  if FUnique then
    AJSon.AddPair('unique', TJSonBool.Create(FUnique));
end;

{ TTEntityIndexes }

constructor TTEntityIndexes.Create(const AEntity: ITEntity);
begin
  inherited Create;
  FEntity := AEntity;
  FIndexes := TObjectList<TTEntityIndex>.Create(True);
end;

destructor TTEntityIndexes.Destroy;
begin
  FIndexes.Free;
  inherited Destroy;
end;

procedure TTEntityIndexes.NotifyChanged;
begin
  FEntity.MarkAsModified;
end;

function TTEntityIndexes.GetIndexes: TList<TTEntityIndex>;
begin
  result := FIndexes;
end;

function TTEntityIndexes.AddIndex: TTEntityIndex;
begin
  result := TTEntityIndex.Create(FEntity);
  try
    FIndexes.Add(result);
  except
    result.Free;
    raise;
  end;
  NotifyChanged;
end;

procedure TTEntityIndexes.DeleteIndex(const AIndex: TTEntityIndex);
begin
  FIndexes.Remove(AIndex);
  NotifyChanged;
end;

function TTEntityIndexes.FindIndexUsing(
  const AColumn: TTAbstractColumn): TTEntityIndex;
var
  LIndex: TTEntityIndex;
begin
  result := nil;
  for LIndex in FIndexes do
    if (not Assigned(result)) and LIndex.Contains(AColumn) then
      result := LIndex;
end;

function TTEntityIndexes.FindUniqueIndexUsing(
  const AColumn: TTAbstractColumn): TTEntityIndex;
var
  LIndex: TTEntityIndex;
begin
  result := nil;
  for LIndex in FIndexes do
    if (not Assigned(result)) and LIndex.Unique and
      LIndex.Contains(AColumn) then
      result := LIndex;
end;

procedure TTEntityIndexes.FromJSon(
  const AJSon: TJSonArray; const AColumns: TTColumns);
var
  LValue: TJSonValue;
  LIndex: TTEntityIndex;
begin
  for LValue in AJSon do
  begin
    LIndex := TTEntityIndex.Create(FEntity);
    try
      LIndex.FromJSon(LValue, AColumns);
      FIndexes.Add(LIndex);
    except
      LIndex.Free;
      raise;
    end;
  end;
end;

procedure TTEntityIndexes.ToJSon(const AJSon: TJSonArray);
var
  LIndex: TTEntityIndex;
  LObject: TJSonObject;
begin
  for LIndex in FIndexes do
  begin
    LObject := TJSonObject.Create;
    try
      LIndex.ToJSon(LObject);
      AJSon.AddElement(LObject);
    except
      LObject.Free;
      raise;
    end;
  end;
end;

{$IF CompilerVersion < 35}

{ TNoRefCountObject  }

function TNoRefCountObject.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  if GetInterface(IID, Obj) then
    Result := S_OK
  else
    Result := E_NOINTERFACE;
end;

function TNoRefCountObject._AddRef: Integer;
begin
  Result := -1;
end;

function TNoRefCountObject._Release: Integer;
begin
  Result := -1;
end;

{$ENDIF}

{ TTEntity }

constructor TTEntity.Create(const AEntities: ITEntities);
begin
  inherited Create;
  FID := GetNewID;
  FEntityStatus := TTEntityStatus.esUnmodified;
  FColumns := TTColumns.Create(AEntities, Self);
  FIndexes := TTEntityIndexes.Create(Self);
end;

destructor TTEntity.Destroy;
begin
  FIndexes.Free;
  FColumns.Free;
  inherited Destroy;
end;

function TTEntity.GetNewID: String;
var
  LID: String;
begin
  LID := TGUID.NewGuid().ToString().ToLower();
  result := LID.Substring(1, LID.Length - 2);
end;

procedure TTEntity.SetName(const AValue: String);
begin
  if not FName.Equals(AValue) then
  begin
    FName := AValue;
    MarkAsModified;
  end;
end;

procedure TTEntity.SetTableName(const AValue: String);
begin
  if not FTableName.Equals(AValue) then
  begin
    FTableName := AValue;
    MarkAsModified;
  end;
end;

procedure TTEntity.SetSequenceName(const AValue: String);
begin
  if not FSequenceName.Equals(AValue) then
  begin
    FSequenceName := AValue;
    MarkAsModified;
  end;
end;

procedure TTEntity.Delete;
begin
  MarkAsDeleted;
end;

procedure TTEntity.MarkAsModified;
begin
  FEntityStatus := TTEntityStatus.esModified;
end;

procedure TTEntity.MarkAsDeleted;
begin
  FEntityStatus := TTEntityStatus.esDeleted;
end;

procedure TTEntity.LoadFromFile(const AFileName: String);
var
  LJSon: TJSonValue;
begin
  LJSon := TJSonObject.ParseJSonValue(
    TFile.ReadAllText(AFileName), False, True);
  try
    FromJSon(LJSon);
  finally
    LJSon.Free;
  end;
end;

procedure TTEntity.SaveToFile(const AFileName: String);
var
  LJSon: TJSonObject;
begin
  LJSon := TJSonObject.Create;
  try
    ToJSon(LJSon);
    TFile.WriteAllText(AFileName, LJSon.Format(2));
  finally
    LJSon.Free;
  end;
end;

procedure TTEntity.FromJSon(const AJSon: TJSonValue);
var
  LIndexes: TJSonArray;
begin
  FID := AJSon.GetValue<String>('id', String.Empty);
  FName := AJSon.GetValue<String>('name', String.Empty);
  FTableName := AJSon.GetValue<String>('tableName', String.Empty);
  FSequenceName := AJSon.GetValue<String>('sequenceName', String.Empty);
  FColumns.FromJSon(AJSon.GetValue<TJSonArray>('columns', nil));
  LIndexes := AJSon.GetValue<TJSonArray>('indexes', nil);
  if Assigned(LIndexes) then
    FIndexes.FromJSon(LIndexes, FColumns);
end;

procedure TTEntity.ToJSon(const AJSon: TJSonObject);
begin
  AJSon.AddPair('id', FID);
  AJSon.AddPair('name', FName);
  AJSon.AddPair('tableName', FTableName);
  AJSon.AddPair('sequenceName', FSequenceName);
  ColumnsToJSon(AJSon);
  IndexesToJSon(AJSon);
end;

procedure TTEntity.ColumnsToJSon(const AJSon: TJSonObject);
var
  LArray: TJSonArray;
begin
  LArray := TJSonArray.Create;
  try
    FColumns.ToJSon(LArray);
    AJSon.AddPair('columns', LArray);
  except
    LArray.Free;
    raise;
  end;
end;

procedure TTEntity.IndexesToJSon(const AJSon: TJSonObject);
var
  LArray: TJSonArray;
begin
  if FIndexes.Indexes.Count > 0 then
  begin
    LArray := TJSonArray.Create;
    try
      FIndexes.ToJSon(LArray);
      AJSon.AddPair('indexes', LArray);
    except
      LArray.Free;
      raise;
    end;
  end;
end;

{ TTRelation }

constructor TTRelation.Create(
  const ATableName: String;
  const AColumnName: String;
  const ACascade: Boolean);
begin
  FTableName := ATableName;
  FColumnName := AColumnName;
  FCascade := ACascade;
end;

{ TTEntities }

constructor TTEntities.Create;
begin
  inherited Create;
  FEntities := TObjectList<TTEntity>.Create(True);
  FEntityUses := TObjectDictionary<
    TTEntity, TList<TTEntity>>.Create([doOwnsValues]);
  FEntityRelations := TObjectDictionary<
    TTEntity, TList<TTRelation>>.Create([doOwnsValues]);
end;

destructor TTEntities.Destroy;
begin
  FEntityRelations.Free;
  FEntityUses.Free;
  FEntities.Free;
  inherited Destroy;
end;

function TTEntities.GetEntities: TList<TTEntity>;
begin
  result := FEntities;
end;

procedure TTEntities.AddEntity(const AEntity: TTEntity);
var
  LPrimaryKey, LVersion: TTColumn;
begin
  LPrimaryKey := TTColumn.Create(Self, AEntity);
  try
    LPrimaryKey.Name := 'ID';
    LPrimaryKey.ColumnName := 'ID';
    LPrimaryKey.DataType := TTDataType.dtPrimaryKey;

    LVersion := TTColumn.Create(Self, AEntity);
    try
      LVersion.Name := 'VersionID';
      LVersion.ColumnName := 'VersionID';
      LVersion.DataType := TTDataType.dtVersion;

      AEntity.Columns.AddColumn(LVersion);
      AEntity.Columns.AddColumn(LPrimaryKey);
    except
      LVersion.Free;
      raise;
    end;
  except
    LPrimaryKey.Free;
    raise;
  end;

  FEntities.Add(AEntity);
end;

procedure TTEntities.DeleteEntity(const AEntity: TTEntity);
begin
  AEntity.Delete;
end;

function TTEntities.GetEntityUses(
  const AEntity: TTEntity): TList<TTEntity>;
var
  LResult: TList<TTEntity>;
begin
  result := nil;
  if FEntityUses.TryGetValue(AEntity, LResult) then
    result := LResult;
end;

function TTEntities.GetEntityRelations(
  const AEntity: TTEntity): TList<TTRelation>;
var
  LResult: TList<TTRelation>;
begin
  result := nil;
  if FEntityRelations.TryGetValue(AEntity, LResult) then
    result := LResult;
end;

procedure TTEntities.AddEntityUses(const AEntity: TTEntity);
var
  LList: TList<TTEntity>;
begin
  LList := TList<TTEntity>.Create;
  try
    FEntityUses.Add(AEntity, LList);
  except
    LList.Free;
    raise;
  end;
end;

procedure TTEntities.AddEntityRelations(const AEntity: TTEntity);
var
  LList: TList<TTRelation>;
begin
  LList := TList<TTRelation>.Create;
  try
    FEntityRelations.Add(AEntity, LList);
  except
    LList.Free;
    raise;
  end;
end;

procedure TTEntities.CalculateUsesAndRelations;
var
  LEntity, LUsedEntity: TTEntity;
  LColumn: TTAbstractColumn;
  LUses: TList<TTEntity>;
  LRelations: TList<TTRelation>;
begin
  FEntityUses.Clear;
  FEntityRelations.Clear;
  for LEntity in FEntities do
  begin
    AddEntityUses(LEntity);
    AddEntityRelations(LEntity);
  end;

  for LEntity in FEntities do
    if FEntityUses.TryGetValue(LEntity, LUses) then
      for LColumn in LEntity.Columns.Columns do
        if LColumn is TTObjectColumn then
        begin
          LUsedEntity := SearchEntityByName(TTObjectColumn(LColumn).ObjectName);
          if (LUsedEntity <> LEntity) and
            (not LUses.Contains(LUsedEntity)) then
            LUses.Add(LUsedEntity);

          if LColumn is TTLazyListColumn then
          begin
            if FEntityRelations.TryGetValue(LEntity, LRelations) then
              LRelations.Add(
                TTRelation.Create(
                  LUsedEntity.TableName,
                  LColumn.ColumnName,
                  True));
          end
          else
            if FEntityRelations.TryGetValue(LUsedEntity, LRelations) then
              LRelations.Add(
                TTRelation.Create(
                  LEntity.TableName,
                  LColumn.ColumnName,
                  False));
        end;
end;

function TTEntities.SearchEntityByName(const AName: String): TTEntity;
var
  LEntity: TTEntity;
begin
  result := nil;
  for LEntity in FEntities do
    if String.Compare(LEntity.Name, AName, True) = 0 then
    begin
      result := LEntity;
      Break;
    end;

  if not Assigned(result) then
    raise ETExpertException.CreateFmt(SEntityNotFound, [AName]);
end;

function TTEntities.GetObjectName(const AID: String): String;
var
  LEntity: TTEntity;
begin
  result := String.Empty;
  for LEntity in FEntities do
    if String.Compare(LEntity.ID, AID) = 0 then
    begin
      result := LEntity.Name;
      Break;
    end;
end;

function TTEntities.GetTableName(const AID: String): String;
var
  LEntity: TTEntity;
begin
  result := String.Empty;
  for LEntity in FEntities do
    if String.Compare(LEntity.ID, AID) = 0 then
    begin
      result := LEntity.TableName;
      Break;
    end;
end;

procedure TTEntities.LoadFromDirectory(const APath: String);
var
  LFile: String;
  LEntity: TTEntity;
begin
  for LFile in TDirectory.GetFiles(APath, '*.json') do
  begin
    LEntity := TTEntity.Create(Self);
    try
      LEntity.LoadFromFile(LFile);
      FEntities.Add(LEntity);
    except
      LEntity.Free;
      raise;
    end;
  end;
end;

procedure TTEntities.SaveToDirectory(const APath: String);
var
  LEntity: TTEntity;
  LFile: String;
begin
  for LEntity in FEntities do
  begin
    LFile := TPath.Combine(APath, Format('%s.json', [LEntity.Name.ToLower()]));
    case LEntity.EntityStatus of
      esModified:
        LEntity.SaveToFile(LFile);

      esDeleted:
        TFile.Delete(LFile);
    end;
  end;
end;

end.
