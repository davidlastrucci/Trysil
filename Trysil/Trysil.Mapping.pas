(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Mapping;

interface

uses
  System.Classes,
  System.SysUtils,
  System.TypInfo,
  System.Rtti,
  System.Generics.Collections,
  System.Generics.Defaults,
  System.Hash,
  Data.DB,

  Trysil.Consts,
  Trysil.Types,
  Trysil.Exceptions,
  Trysil.Classes,
  Trysil.Events.Abstract,
  Trysil.Attributes,
  Trysil.Validation,
  Trysil.Validation.Attributes,
  Trysil.Events.Attributes,
  Trysil.Cache,
  Trysil.Generics.Collections,
  Trysil.Factory,
  Trysil.Rtti;

type

{ TTValidationMap }

  TTValidationMap = class
  strict private
    FValidation: TValidationAttribute;
  public
    constructor Create(const AValidation: TValidationAttribute);

    procedure Validate(
      const AColumnName: String;
      const AValue: TValue;
      const AErrors: TTValidationErrors);
  end;

{ TTValidationsMap }

  TTValidationsMap = class
  strict private
    FValidations: TTObjectList<TTValidationMap>;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const AValidation: TTValidationMap);
    procedure Validate(
      const AColumnName: String;
      const AValue: TValue;
      const AErrors: TTValidationErrors);
  end;

{ TTColumnMap }

  TTColumnMap = class
  strict private
    FMember: TTRttiMember;
    FName: String;
    FTableName: String;
    FAliasName: String;
    FSqlReference: String;
    FDisplayName: String;
    FValidations: TTValidationsMap;
    FIsGuid: Boolean;
    FIsInteger: Boolean;
    FIsInt64: Boolean;
    FIsCurrency: Boolean;
    FNotFilterable: Boolean;

    function GetLookupName: String;
    function GetIsFilterable: Boolean;
    function GetValidationColumnName: String;
    procedure SearchValidations(const ARttiMember: TRttiMember);
  public
    constructor Create(const AName: String); overload;
    constructor Create(
      const AName: String; const AField: TRttiField); overload;
    constructor Create(
      const AName: String; const AProperty: TRttiProperty); overload;
    constructor Create(
      const ATableName: String;
      const AName: String;
      const AField: TRttiField); overload;
    constructor Create(
      const ATableName: String;
      const AName: String;
      const AProperty: TRttiProperty); overload;

    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure Validate(
      const AEntity: TObject;
      const AErrors: TTValidationErrors);

    property Member: TTRttiMember read FMember;
    property Name: String read FName;
    property TableName: String read FTableName;
    property AliasName: String read FAliasName write FAliasName;
    property SqlReference: String
      read FSqlReference write FSqlReference;
    property LookupName: String read GetLookupName;
    property ValidationColumnName: String read GetValidationColumnName;
    property IsGuid: Boolean read FIsGuid;
    property IsInteger: Boolean read FIsInteger;
    property IsInt64: Boolean read FIsInt64;
    property IsCurrency: Boolean read FIsCurrency;
    property IsFilterable: Boolean read GetIsFilterable;
  end;

{ TTChangeTrackingMap }

  TTChangeTrackingMap = class
  strict private
    FChangedAt: TTColumnMap;
    FChangedBy: TTColumnMap;
  private // internal
    procedure SetChangedAt(const AColumnMap: TTColumnMap);
    procedure SetChangedBy(const AColumnMap: TTColumnMap);
  public
    property ChangedAt: TTColumnMap read FChangedAt;
    property ChangedBy: TTColumnMap read FChangedBy;
  end;

{ TTColumnsMap }

  TTColumnsMap = class
  strict private
    class var FComparer: IEqualityComparer<String>;

    class constructor ClassCreate;
  strict private
    FColumns: TTObjectList<TTColumnMap>;
    FLookup: TDictionary<String, TTColumnMap>;

    FCreatedChangeTracking: TTChangeTrackingMap;
    FUpdatedChangeTracking: TTChangeTrackingMap;
    FDeletedChangeTracking: TTChangeTrackingMap;

    function GetEmpty: Boolean;
    function FindByCompare(const ALookupName: String): TTColumnMap;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const AColumn: TTColumnMap);

    function GetEnumerator(): TTListEnumerator<TTColumnMap>;

    function IsCreatedChangeTracking(const AColumn: TTColumnMap): Boolean;
    function IsUpdatedChangeTracking(const AColumn: TTColumnMap): Boolean;
    function IsDeletedChangeTracking(const AColumn: TTColumnMap): Boolean;
    function IsChangeTracking(const AColumn: TTColumnMap): Boolean;
    function ChangeTrackingColumns: TArray<TTColumnMap>;

    function Find(const ALookupName: String): TTColumnMap;
    procedure RebuildLookup;

    property Empty: Boolean read GetEmpty;

    property CreatedChangeTracking: TTChangeTrackingMap read FCreatedChangeTracking;
    property UpdatedChangeTracking: TTChangeTrackingMap read FUpdatedChangeTracking;
    property DeletedChangeTracking: TTChangeTrackingMap read FDeletedChangeTracking;
  end;

{ TTDetailColumnMap }

  TTDetailColumnMap = class
  strict private
    FMember: TTRttiMember;
    FName: String;
    FDetailName: String;
  public
    constructor Create(
      const AName: String; const ADetailName: String); overload;
    constructor Create(
      const AName: String;
      const ADetailName: String;
      const AField: TRttiField); overload;
    constructor Create(
      const AName: String;
      const ADetailName: String;
      const AProperty: TRttiProperty); overload;

    destructor Destroy; override;

    property Member: TTRttiMember read FMember;
    property Name: String read FName;
    property DetailName: String read FDetailName;
  end;

{ TTDetailColumnsMap }

  TTDetailColumnsMap = class
  strict private
    FColumns: TTObjectList<TTDetailColumnMap>;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const AColumn: TTDetailColumnMap);

    function GetEnumerator(): TTListEnumerator<TTDetailColumnMap>;
  end;

{ TTRelationMap }

  TTRelationMap = class
  strict private
    FTableName: String;
    FColumnName: String;
    FIsCascade: Boolean;
  public
    constructor Create(
      const ATableName: String;
      const AColumnName: String;
      const AIsCascade: Boolean);

    property TableName: String read FTableName;
    property ColumnName: String read FColumnName;
    property IsCascade: Boolean read FIsCascade;
  end;

{ TTRelationsMap }

  TTRelationsMap = class
  strict private
    FRelations: TTObjectList<TTRelationMap>;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const ARelation: TTRelationMap);

    function GetEnumerator(): TTListEnumerator<TTRelationMap>;
  end;

{ TTJoinMap }

  TTJoinMap = class
  strict private
    FJoinKind: TJoinKind;
    FTableName: String;
    FAlias: String;
    FSourceTableOrAlias: String;
    FSourceColumnName: String;
    FTargetColumnName: String;
  public
    constructor Create(
      const AJoinKind: TJoinKind;
      const ATableName: String;
      const AAlias: String;
      const ASourceTableOrAlias: String;
      const ASourceColumnName: String;
      const ATargetColumnName: String);

    property JoinKind: TJoinKind read FJoinKind;
    property TableName: String read FTableName;
    property Alias: String read FAlias;
    property SourceTableOrAlias: String read FSourceTableOrAlias;
    property SourceColumnName: String read FSourceColumnName;
    property TargetColumnName: String read FTargetColumnName;
  end;

{ TTJoinsMap }

  TTJoinsMap = class
  strict private
    FJoins: TTObjectList<TTJoinMap>;

    function GetIsEmpty: Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(
      const AJoinKind: TJoinKind;
      const ATableName: String;
      const AAlias: String;
      const ASourceTableOrAlias: String;
      const ASourceColumnName: String;
      const ATargetColumnName: String);
    function GetEnumerator(): TTListEnumerator<TTJoinMap>;

    property IsEmpty: Boolean read GetIsEmpty;
  end;

{ TTValidatorMap }

  TTValidatorMap = class
  strict private
    FMethod: TRttiMethod;
    FParameters: TArray<TRttiParameter>;
  public
    constructor Create(const AMedhod: TRttiMethod);

    property Method: TRttiMethod read FMethod;
    property Parameters: TArray<TRttiParameter> read FParameters;
  end;

{ TTValidatorsMap }

  TTValidatorsMap = class
  strict private
    FValidators: TTObjectList<TTValidatorMap>;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const AValidator: TTValidatorMap);

    function GetEnumerator(): TTListEnumerator<TTValidatorMap>;
  end;

{ TTEventsMap }

  TTEventsMap = class
  strict private
    FInsertEventClass: TTEventClass;
    FUpdateEventClass: TTEventClass;
    FDeleteEventClass: TTEventClass;

    procedure SetInsertTypeInfo(const AAttribute: TEventAttribute);
    procedure SetUpdateTypeInfo(const AAttribute: TEventAttribute);
    procedure SetDeleteTypeInfo(const AAttribute: TEventAttribute);
  private // internal
    procedure SetEvent(const AAttribute: TEventAttribute);
  public
    constructor Create;

    property InsertEventClass: TTEventClass read FInsertEventClass;
    property UpdateEventClass: TTEventClass read FUpdateEventClass;
    property DeleteEventClass: TTEventClass read FDeleteEventClass;
  end;

{ TTTableEventMethodMap }

  TTTableEventMethodMap = class
  strict private
    FEventMethodType: TTEventMethodType;
    FMethod: TRttiMethod;
  public
    constructor Create(
      const AEventMethodType: TTEventMethodType; const AMethod: TRttiMethod);

    property EventMethodType: TTEventMethodType read FEventMethodType;
    property Method: TRttiMethod read FMethod;
  end;

{ TTTableEventMethodsMap }

  TTTableEventMethodsMap = class
  strict private
    FMethods: TTObjectList<TTTableEventMethodMap>;

    function IsSameSlot(
      const AFirst: TRttiMethod; const ASecond: TRttiMethod): Boolean;
    function Contains(
      const AEventMethodType: TTEventMethodType;
      const AMethod: TRttiMethod): Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(
      const AEventMethodType: TTEventMethodType; const AMethod: TRttiMethod);

    function GetEnumerator(): TTListEnumerator<TTTableEventMethodMap>;
  end;

{ TTWhereParameterMap }

  TTWhereParameterMap = class
  strict private
    FName: String;
    FDataType: TFieldType;
    FSize: Integer;
    FValue: TTValue;
  public
    constructor Create(
      const AName: String;
      const ADataType: TFieldType;
      const ASize: Integer;
      const AValue: TTValue); overload;

    property Name: String read FName;
    property DataType: TFieldType read FDataType;
    property Size: Integer read FSize;
    property Value: TTValue read FValue;
  end;

{ TTWhereParametersMap }

  TTWhereParametersMap = class
  strict private
    FParameters: TTObjectList<TTWhereParameterMap>;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Add(const AWhereParameterMap: TTWhereParameterMap);

    function GetEnumerator(): TTListEnumerator<TTWhereParameterMap>;
  end;

{ TTTableMap }

  TTTableMap = class
  strict private
    FContext: TRttiContext;
    FTypeInfo: PTypeInfo;

    FName: String;
    FSequenceName: String;
    FWhereClause: String;
    FWhereParameters: TTWhereParametersMap;
    FPrimaryKey: TTColumnMap;
    FVersionColumn: TTColumnMap;
    FColumns: TTColumnsMap;
    FDetailColumns: TTDetailColumnsMap;
    FRelations: TTRelationsMap;
    FJoins: TTJoinsMap;
    FValidators: TTValidatorsMap;
    FEvents: TTEventsMap;
    FEventMethods: TTTableEventMethodsMap;

    function GetHasJoins: Boolean;

    procedure SetTableName(const AName: String);
    procedure SetSequenceName(const AName: String);
    procedure SetWhereClause(const AWhereClause: String);

    function InitializeTableAttributes(
      const AAttribute: TCustomAttribute): Boolean;
    procedure InitializeOtherAttributes(const AAttribute: TCustomAttribute);

    procedure InitializeTable(const AType: TRttiType);
    procedure InitializeColumns(const AType: TRttiType);
    procedure InitializeValidators(const AType: TRttiType);
    procedure InitializeEvents(const AType: TRttiType);

    function CreateColumnMap(
      const ATableName: String;
      const AName: String;
      const AObject: TRttiObject): TTColumnMap;
    function CreateDetailColumnMap(
      const AName: String;
      const ADetailName: String;
      const AObject: TRttiObject): TTDetailColumnMap;
    class function MemberName(const AObject: TRttiObject): String; static;
    class function JoinAliasName(
      const AAlias: String;
      const AColumnName: String): String; static;
    procedure CheckColumnAttributes(const AObject: TRttiObject);
    procedure SearchColumnAttribute(const AObject: TRttiObject);
    procedure InitializePrimaryKey(
      const AObject: TRttiObject; const AColumnMap: TTColumnMap);
    procedure InitializeVersionColumn(
      const AObject: TRttiObject; const AColumnMap: TTColumnMap);
    procedure CheckChangeTrackingAttribute(
      const AAttribute: TCustomAttribute;
      const AAttributeClassAt: TClass;
      const AAttributeClassBy: TClass;
      const AChangeTrackingMap: TTChangeTrackingMap;
      const AColumnMap: TTColumnMap);
    procedure InitializeChangeTrackingColumn(
      const AObject: TRttiObject; const AColumnMap: TTColumnMap);
    procedure CheckDeletedChangeTracking;
    procedure CheckDuplicateChangeTracking;
    procedure CheckKeyColumn(
      const AColumnMap: TTColumnMap;
      const ADescription: String);
    procedure CheckKeyColumns;
    procedure CheckPrimaryKeyType;
    function IsPrimaryKeyType(const AType: TRttiType): Boolean;
    procedure InitializeJoinAliases;
  public
    constructor Create(
      const AContext: TRttiContext; const ATypeInfo: PTypeInfo);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    property EntityTypeInfo: PTypeInfo read FTypeInfo;
    property Name: String read FName;
    property SequenceName: String read FSequenceName;
    property WhereClause: String read FWhereClause;
    property WhereParameters: TTWhereParametersMap read FWhereParameters;
    property PrimaryKey: TTColumnMap read FPrimaryKey;
    property VersionColumn: TTColumnMap read FVersionColumn;
    property Columns: TTColumnsMap read FColumns;
    property DetailColumns: TTDetailColumnsMap read FDetailColumns;
    property Relations: TTRelationsMap read FRelations;
    property Joins: TTJoinsMap read FJoins;
    property HasJoins: Boolean read GetHasJoins;
    property Validators: TTValidatorsMap read FValidators;

    property Events: TTEventsMap read FEvents;
    property EventMethods: TTTableEventMethodsMap read FEventMethods;
  end;

{ TTMapper }

  TTMapper = class(TTCache<PTypeInfo, TTTableMap>)
  strict private
    class var FInstance: TTMapper;

    class constructor ClassCreate;
    class destructor ClassDestroy;
  strict private
    FContext: TRttiContext;
  strict protected
    function CreateObject(const ATypeInfo: PTypeInfo): TTTableMap; override;
  public
    constructor Create;
    destructor Destroy; override;

    function Load<T: class>(): TTTableMap; overload;
    function Load(const ATypeInfo: PTypeInfo): TTTableMap; overload;

    class property Instance: TTMapper read FInstance;
  end;

implementation

{ TTValidationMap }

constructor TTValidationMap.Create(const AValidation: TValidationAttribute);
begin
  inherited Create;
  FValidation := AValidation;
end;

procedure TTValidationMap.Validate(
  const AColumnName: String;
  const AValue: TValue;
  const AErrors: TTValidationErrors);
begin
  FValidation.Validate(AColumnName, AValue, AErrors);
end;

{ TTValidationsMap }

constructor TTValidationsMap.Create;
begin
  inherited Create;
  FValidations := TTObjectList<TTValidationMap>.Create(True);
end;

destructor TTValidationsMap.Destroy;
begin
  FValidations.Free;
  inherited Destroy;
end;

procedure TTValidationsMap.Add(const AValidation: TTValidationMap);
begin
  FValidations.Add(AValidation);
end;

procedure TTValidationsMap.Validate(
  const AColumnName: String;
  const AValue: TValue;
  const AErrors: TTValidationErrors);
var
  LValidation: TTValidationMap;
begin
  for LValidation in FValidations do
    LValidation.Validate(AColumnName, AValue, AErrors);
end;

{ TTColumnMap }

constructor TTColumnMap.Create(const AName: String);
begin
  inherited Create;
  FMember := nil;
  FName := AName;
  FTableName := String.Empty;
  FAliasName := String.Empty;
  FSqlReference := FName;
  FDisplayName := String.Empty;
  FValidations := TTValidationsMap.Create;
end;

constructor TTColumnMap.Create(const AName: String; const AField: TRttiField);
begin
  Create(AName);
  FMember := TTRttiField.Create(AField);
  SearchValidations(AField);
end;

constructor TTColumnMap.Create(
  const AName: String; const AProperty: TRttiProperty);
begin
  Create(AName);
  FMember := TTRttiProperty.Create(AProperty);
  SearchValidations(AProperty);
end;

constructor TTColumnMap.Create(
  const ATableName: String;
  const AName: String;
  const AField: TRttiField);
begin
  Create(AName);
  FTableName := ATableName;
  FMember := TTRttiField.Create(AField);
  SearchValidations(AField);
end;

constructor TTColumnMap.Create(
  const ATableName: String;
  const AName: String;
  const AProperty: TRttiProperty);
begin
  Create(AName);
  FTableName := ATableName;
  FMember := TTRttiProperty.Create(AProperty);
  SearchValidations(AProperty);
end;

destructor TTColumnMap.Destroy;
begin
  FValidations.Free;
  FMember.Free;
  inherited Destroy;
end;

procedure TTColumnMap.AfterConstruction;
begin
  inherited AfterConstruction;
  FIsGuid := Assigned(FMember) and (
    TTRtti.IsSameType(TypeInfo(TGuid), FMember.RttiType) or
    TTRtti.IsSameType(TypeInfo(TTNullable<TGuid>), FMember.RttiType));
  FIsInteger := Assigned(FMember) and (
    TTRtti.IsSameType(TypeInfo(Integer), FMember.RttiType) or
    TTRtti.IsSameType(TypeInfo(TTNullable<Integer>), FMember.RttiType));
  FIsInt64 := Assigned(FMember) and (
    TTRtti.IsSameType(TypeInfo(Int64), FMember.RttiType) or
    TTRtti.IsSameType(TypeInfo(TTNullable<Int64>), FMember.RttiType));
  FIsCurrency := Assigned(FMember) and (
    TTRtti.IsSameType(TypeInfo(Currency), FMember.RttiType) or
    TTRtti.IsSameType(TypeInfo(TTNullable<Currency>), FMember.RttiType));
end;

procedure TTColumnMap.SearchValidations(const ARttiMember: TRttiMember);
var
  LAttribute: TCustomAttribute;
begin
  for LAttribute in ARttiMember.GetAttributes do
    if LAttribute is TDisplayNameAttribute then
      FDisplayName := TDisplayNameAttribute(LAttribute).DisplayName
    else if LAttribute is TNotFilterableAttribute then
      FNotFilterable := True
    else if LAttribute is TValidationAttribute then
      FValidations.Add(
        TTValidationMap.Create(TValidationAttribute(LAttribute)));
end;

function TTColumnMap.GetLookupName: String;
begin
  if not FAliasName.IsEmpty then
    result := FAliasName
  else
    result := FName;
end;

function TTColumnMap.GetIsFilterable: Boolean;
begin
  result := not FNotFilterable;
end;

function TTColumnMap.GetValidationColumnName: String;
begin
  result := FDisplayName;
  if result.IsEmpty then
    result := FName;
end;

procedure TTColumnMap.Validate(
  const AEntity: TObject; const AErrors: TTValidationErrors);
begin
  FValidations.Validate(
    GetValidationColumnName, FMember.GetValue(AEntity), AErrors);
end;

{ TTChangeTrackingMap }

procedure TTChangeTrackingMap.SetChangedAt(const AColumnMap: TTColumnMap);
begin
  if Assigned(FChangedAt) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SDuplicateChangedAtAttribute), [
        AColumnMap.Name]);
  if not TTRtti.IsSameType(
    TypeInfo(TTNullable<TDateTime>), AColumnMap.Member.RttiType) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SInvalidChangedAtType), [AColumnMap.Name]);
  FChangedAt := AColumnMap;
end;

procedure TTChangeTrackingMap.SetChangedBy(const AColumnMap: TTColumnMap);
begin
  if Assigned(FChangedBy) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SDuplicateChangedByAttribute), [
        AColumnMap.Name]);
  if not (AColumnMap.Member.RttiType.TypeKind in [
    tkString, tkLString, tkWString, tkUString]) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SInvalidChangedByType), [AColumnMap.Name]);
  FChangedBy := AColumnMap;
end;

{ TTColumnsMap }

class constructor TTColumnsMap.ClassCreate;
begin
  FComparer := TTIdentifier.Comparer;
end;

constructor TTColumnsMap.Create;
begin
  inherited Create;
  FColumns := TTObjectList<TTColumnMap>.Create(True);
  FLookup := TDictionary<String, TTColumnMap>.Create(FComparer);
  FCreatedChangeTracking := TTChangeTrackingMap.Create;
  FUpdatedChangeTracking := TTChangeTrackingMap.Create;
  FDeletedChangeTracking := TTChangeTrackingMap.Create;
end;

destructor TTColumnsMap.Destroy;
begin
  FDeletedChangeTracking.Free;
  FUpdatedChangeTracking.Free;
  FCreatedChangeTracking.Free;
  FLookup.Free;
  FColumns.Free;
  inherited Destroy;
end;

procedure TTColumnsMap.Add(const AColumn: TTColumnMap);
begin
  FColumns.Add(AColumn);
  if not FLookup.ContainsKey(AColumn.LookupName) then
    FLookup.Add(AColumn.LookupName, AColumn);
end;

function TTColumnsMap.FindByCompare(
  const ALookupName: String): TTColumnMap;
var
  LColumn: TTColumnMap;
begin
  result := nil;
  for LColumn in FColumns do
    if TTIdentifier.Same(LColumn.LookupName, ALookupName) then
    begin
      result := LColumn;
      Break;
    end;
end;

function TTColumnsMap.Find(const ALookupName: String): TTColumnMap;
begin
  if not FLookup.TryGetValue(ALookupName, result) then
    result := FindByCompare(ALookupName);
end;

procedure TTColumnsMap.RebuildLookup;
var
  LColumn: TTColumnMap;
begin
  FLookup.Clear;
  for LColumn in FColumns do
    if not FLookup.ContainsKey(LColumn.LookupName) then
      FLookup.Add(LColumn.LookupName, LColumn);
end;

function TTColumnsMap.ChangeTrackingColumns: TArray<TTColumnMap>;
begin
  result := [
    FCreatedChangeTracking.ChangedAt,
    FCreatedChangeTracking.ChangedBy,
    FUpdatedChangeTracking.ChangedAt,
    FUpdatedChangeTracking.ChangedBy,
    FDeletedChangeTracking.ChangedAt,
    FDeletedChangeTracking.ChangedBy];
end;

function TTColumnsMap.GetEmpty: Boolean;
begin
  result := (FColumns.Count = 0);
end;

function TTColumnsMap.GetEnumerator: TTListEnumerator<TTColumnMap>;
begin
  result := TTListEnumerator<TTColumnMap>.Create(FColumns);
end;

function TTColumnsMap.IsCreatedChangeTracking(
  const AColumn: TTColumnMap): Boolean;
begin
  result := (AColumn = FCreatedChangeTracking.ChangedAt) or
    (AColumn = FCreatedChangeTracking.ChangedBy);
end;

function TTColumnsMap.IsUpdatedChangeTracking(
  const AColumn: TTColumnMap): Boolean;
begin
  result := (AColumn = FUpdatedChangeTracking.ChangedAt) or
    (AColumn = FUpdatedChangeTracking.ChangedBy);
end;

function TTColumnsMap.IsDeletedChangeTracking(
  const AColumn: TTColumnMap): Boolean;
begin
  result := (AColumn = FDeletedChangeTracking.ChangedAt) or
    (AColumn = FDeletedChangeTracking.ChangedBy);
end;

function TTColumnsMap.IsChangeTracking(const AColumn: TTColumnMap): Boolean;
begin
  result := IsCreatedChangeTracking(AColumn) or
    IsUpdatedChangeTracking(AColumn) or
    IsDeletedChangeTracking(AColumn);
end;

{ TTDetailColumnMap }

constructor TTDetailColumnMap.Create(
  const AName: String; const ADetailName: String);
begin
  inherited Create;
  FMember := nil;
  FName := AName;
  FDetailName := ADetailName;
end;

constructor TTDetailColumnMap.Create(
  const AName: String;
  const ADetailName: String;
  const AField: TRttiField);
begin
  Create(AName, ADetailName);
  FMember := TTRttiField.Create(AField);
end;

constructor TTDetailColumnMap.Create(
  const AName: String;
  const ADetailName: String;
  const AProperty: TRttiProperty);
begin
  Create(AName, ADetailName);
  FMember := TTRttiProperty.Create(AProperty);
end;

destructor TTDetailColumnMap.Destroy;
begin
  FMember.Free;
  inherited;
end;

{ TTDetailColumnsMap }

constructor TTDetailColumnsMap.Create;
begin
  inherited Create;
  FColumns := TTObjectList<TTDetailColumnMap>.Create(True);
end;

destructor TTDetailColumnsMap.Destroy;
begin
  FColumns.Free;
  inherited Destroy;
end;

procedure TTDetailColumnsMap.Add(const AColumn: TTDetailColumnMap);
begin
  FColumns.Add(AColumn);
end;

function TTDetailColumnsMap.GetEnumerator: TTListEnumerator<TTDetailColumnMap>;
begin
  result := TTListEnumerator<TTDetailColumnMap>.Create(FColumns);
end;

{ TTRelationMap }

constructor TTRelationMap.Create(
  const ATableName: String;
  const AColumnName: String;
  const AIsCascade: Boolean);
begin
  inherited Create;
  FTableName := ATableName;
  FColumnName := AColumnName;
  FIsCascade := AIsCascade;
end;

{ TTRelationsMap }

constructor TTRelationsMap.Create;
begin
  inherited Create;
  FRelations := TTObjectList<TTRelationMap>.Create(True);
end;

destructor TTRelationsMap.Destroy;
begin
  FRelations.Free;
  inherited Destroy;
end;

procedure TTRelationsMap.Add(const ARelation: TTRelationMap);
begin
  FRelations.Add(ARelation)
end;

function TTRelationsMap.GetEnumerator: TTListEnumerator<TTRelationMap>;
begin
  result := TTListEnumerator<TTRelationMap>.Create(FRelations);
end;

{ TTJoinMap }

constructor TTJoinMap.Create(
  const AJoinKind: TJoinKind;
  const ATableName: String;
  const AAlias: String;
  const ASourceTableOrAlias: String;
  const ASourceColumnName: String;
  const ATargetColumnName: String);
begin
  inherited Create;
  FJoinKind := AJoinKind;
  FTableName := ATableName;
  FAlias := AAlias;
  FSourceTableOrAlias := ASourceTableOrAlias;
  FSourceColumnName := ASourceColumnName;
  FTargetColumnName := ATargetColumnName;
end;

{ TTJoinsMap }

constructor TTJoinsMap.Create;
begin
  inherited Create;
  FJoins := TTObjectList<TTJoinMap>.Create(True);
end;

destructor TTJoinsMap.Destroy;
begin
  FJoins.Free;
  inherited Destroy;
end;

procedure TTJoinsMap.Add(
  const AJoinKind: TJoinKind;
  const ATableName: String;
  const AAlias: String;
  const ASourceTableOrAlias: String;
  const ASourceColumnName: String;
  const ATargetColumnName: String);
var
  LJoinMap: TTJoinMap;
begin
  LJoinMap := TTJoinMap.Create(
    AJoinKind,
    ATableName,
    AAlias,
    ASourceTableOrAlias,
    ASourceColumnName,
    ATargetColumnName);
  try
    FJoins.Add(LJoinMap);
  except
    LJoinMap.Free;
    raise;
  end;
end;

function TTJoinsMap.GetIsEmpty: Boolean;
begin
  result := (FJoins.Count = 0);
end;

function TTJoinsMap.GetEnumerator: TTListEnumerator<TTJoinMap>;
begin
  result := TTListEnumerator<TTJoinMap>.Create(FJoins);
end;

{ TTValidatorMap }

constructor TTValidatorMap.Create(const AMedhod: TRttiMethod);
begin
  inherited Create;
  FMethod := AMedhod;
  FParameters := FMethod.GetParameters;
end;

{ TTValidatorsMap }

constructor TTValidatorsMap.Create;
begin
  inherited Create;
  FValidators := TTObjectList<TTValidatorMap>.Create(True);
end;

destructor TTValidatorsMap.Destroy;
begin
  FValidators.Free;
  inherited Destroy;
end;

procedure TTValidatorsMap.Add(const AValidator: TTValidatorMap);
begin
  FValidators.Add(AValidator);
end;

function TTValidatorsMap.GetEnumerator: TTListEnumerator<TTValidatorMap>;
begin
  result := TTListEnumerator<TTValidatorMap>.Create(FValidators);
end;

{ TTEventsMap }

constructor TTEventsMap.Create;
begin
  inherited Create;
  FInsertEventClass := nil;
  FUpdateEventClass := nil;
  FDeleteEventClass := nil;
end;

procedure TTEventsMap.SetInsertTypeInfo(const AAttribute: TEventAttribute);
begin
  if Assigned(FInsertEventClass) then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SInsertEventAttribute));
  FInsertEventClass := AAttribute.EventClass;
end;

procedure TTEventsMap.SetUpdateTypeInfo(const AAttribute: TEventAttribute);
begin
  if Assigned(FUpdateEventClass) then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SUpdateEventAttribute));
  FUpdateEventClass := AAttribute.EventClass;
end;

procedure TTEventsMap.SetDeleteTypeInfo(const AAttribute: TEventAttribute);
begin
  if Assigned(FDeleteEventClass) then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SDeleteEventAttribute));
  FDeleteEventClass := AAttribute.EventClass;
end;

procedure TTEventsMap.SetEvent(const AAttribute: TEventAttribute);
begin
  if AAttribute is TInsertEventAttribute then
    SetInsertTypeInfo(AAttribute)
  else if AAttribute is TUpdateEventAttribute then
    SetUpdateTypeInfo(AAttribute)
  else if AAttribute is TDeleteEventAttribute then
    SetDeleteTypeInfo(AAttribute);
end;

{ TTTableEventMethodMap }

constructor TTTableEventMethodMap.Create(
  const AEventMethodType: TTEventMethodType; const AMethod: TRttiMethod);
begin
  inherited Create;
  FEventMethodType := AEventMethodType;
  FMethod := AMethod;
end;

{ TTTableEventMethodsMap }

constructor TTTableEventMethodsMap.Create;
begin
  inherited Create;
  FMethods := TTObjectList<TTTableEventMethodMap>.Create(True);
end;

destructor TTTableEventMethodsMap.Destroy;
begin
  FMethods.Free;
  inherited Destroy;
end;

function TTTableEventMethodsMap.IsSameSlot(
  const AFirst: TRttiMethod; const ASecond: TRttiMethod): Boolean;
begin
  result :=
    (AFirst.DispatchKind = TDispatchKind.dkVtable) and
    (ASecond.DispatchKind = TDispatchKind.dkVtable) and
    (AFirst.VirtualIndex = ASecond.VirtualIndex);
end;

function TTTableEventMethodsMap.Contains(
  const AEventMethodType: TTEventMethodType;
  const AMethod: TRttiMethod): Boolean;
var
  LMethod: TTTableEventMethodMap;
begin
  result := False;
  for LMethod in FMethods do
    if (LMethod.EventMethodType = AEventMethodType) and
      IsSameSlot(LMethod.Method, AMethod) then
      result := True;
end;

procedure TTTableEventMethodsMap.Add(
  const AEventMethodType: TTEventMethodType; const AMethod: TRttiMethod);
var
  LMethod: TTTableEventMethodMap;
begin
  if not Contains(AEventMethodType, AMethod) then
  begin
    LMethod := TTTableEventMethodMap.Create(AEventMethodType, AMethod);
    try
      FMethods.Add(LMethod);
    except
      LMethod.Free;
      raise;
    end;
  end;
end;

function TTTableEventMethodsMap.GetEnumerator: TTListEnumerator<TTTableEventMethodMap>;
begin
  result := TTListEnumerator<TTTableEventMethodMap>.Create(FMethods);
end;

{ TTWhereParameterMap }

constructor TTWhereParameterMap.Create(
  const AName: String;
  const ADataType: TFieldType;
  const ASize: Integer;
  const AValue: TTValue);
begin
  inherited Create;
  FName := AName;
  FDataType := ADataType;
  FSize := ASize;
  FValue := AValue;
end;

{ TTWhereParametersMap }

constructor TTWhereParametersMap.Create;
begin
  inherited Create;
  FParameters := TTObjectList<TTWhereParameterMap>.Create(True);
end;

destructor TTWhereParametersMap.Destroy;
begin
  FParameters.Free;
  inherited Destroy;
end;

procedure TTWhereParametersMap.Add(
  const AWhereParameterMap: TTWhereParameterMap);
begin
  FParameters.Add(AWhereParameterMap);
end;

function TTWhereParametersMap.GetEnumerator:
  TTListEnumerator<TTWhereParameterMap>;
begin
  result := TTListEnumerator<TTWhereParameterMap>.Create(FParameters);
end;

{ TTTableMap }

constructor TTTableMap.Create(
  const AContext: TRttiContext; const ATypeInfo: PTypeInfo);
begin
  inherited Create;
  FContext := AContext;
  FTypeInfo := ATypeInfo;

  FName := String.Empty;
  FSequenceName := String.Empty;
  FWhereClause := String.Empty;
  FWhereParameters := TTWhereParametersMap.Create;
  FPrimaryKey := nil;
  FVersionColumn := nil;
  FColumns := TTColumnsMap.Create;
  FDetailColumns := TTDetailColumnsMap.Create;
  FRelations := TTRelationsMap.Create;
  FJoins := TTJoinsMap.Create;
  FValidators := TTValidatorsMap.Create;
  FEvents := TTEventsMap.Create;
  FEventMethods := TTTableEventMethodsMap.Create;
end;

destructor TTTableMap.Destroy;
begin
  FEventMethods.Free;
  FEvents.Free;
  FValidators.Free;
  FJoins.Free;
  FRelations.Free;
  FDetailColumns.Free;
  FColumns.Free;
  FWhereParameters.Free;
  inherited Destroy;
end;

procedure TTTableMap.CheckDuplicateChangeTracking;
var
  LTracked: TArray<TTColumnMap>;
  LIndex: Integer;
  LOther: Integer;
begin
  LTracked := FColumns.ChangeTrackingColumns;

  for LIndex := Low(LTracked) to High(LTracked) do
    for LOther := LIndex + 1 to High(LTracked) do
      if Assigned(LTracked[LIndex]) and Assigned(LTracked[LOther]) and
        TTIdentifier.Same(
          LTracked[LIndex].LookupName, LTracked[LOther].LookupName) then
        raise ETException.CreateFmt(
          TTLanguage.Instance.Translate(SDuplicateChangeTrackingColumn), [
            LTracked[LIndex].Name]);
end;

class function TTTableMap.JoinAliasName(
  const AAlias: String;
  const AColumnName: String): String;
begin
  result := TTIdentifier.JoinAliasName(AAlias, AColumnName);
end;

procedure TTTableMap.InitializeJoinAliases;
var
  LColumnMap: TTColumnMap;
  LResolvedAlias: String;
begin
  for LColumnMap in FColumns do
  begin
    if LColumnMap.TableName.IsEmpty then
      LResolvedAlias := FName
    else
      LResolvedAlias := LColumnMap.TableName;
    LColumnMap.AliasName := JoinAliasName(
      LResolvedAlias, LColumnMap.Name);
    LColumnMap.SqlReference := Format('%s.%s', [
      LResolvedAlias, LColumnMap.Name]);
  end;
  FColumns.RebuildLookup;
end;

procedure TTTableMap.AfterConstruction;
var
  LType: TRttiType;
begin
  inherited AfterConstruction;
  LType := FContext.GetType(FTypeInfo);
  InitializeTable(LType);
  InitializeColumns(LType);
  InitializeValidators(LType);
  InitializeEvents(LType);
  CheckDeletedChangeTracking;
  CheckDuplicateChangeTracking;
  CheckKeyColumns;
  if HasJoins then
    InitializeJoinAliases;
end;

function TTTableMap.GetHasJoins: Boolean;
begin
  result := not FJoins.IsEmpty;
end;

procedure TTTableMap.SetTableName(const AName: String);
begin
  if not FName.IsEmpty then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SDuplicateTableAttribute));
  FName := AName;
end;

procedure TTTableMap.SetSequenceName(const AName: String);
begin
  if not FSequenceName.IsEmpty then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SDuplicateSequenceAttribute));
  FSequenceName := AName;
end;

procedure TTTableMap.SetWhereClause(const AWhereClause: String);
begin
  if not FWhereClause.IsEmpty then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SDuplicateWhereClauseAttribute));
  FWhereClause := AWhereClause;
end;

function TTTableMap.InitializeTableAttributes(
  const AAttribute: TCustomAttribute): Boolean;
begin
  result := True;
  if AAttribute is TTableAttribute then
    SetTableName(TTableAttribute(AAttribute).Name)
  else if AAttribute is TSequenceAttribute then
    SetSequenceName(TSequenceAttribute(AAttribute).Name)
  else if AAttribute is TWhereClauseAttribute then
    SetWhereClause(TWhereClauseAttribute(AAttribute).Where)
  else
    result := False;
end;

procedure TTTableMap.InitializeOtherAttributes(
  const AAttribute: TCustomAttribute);
var
  LWhereClauseParameterAttribute: TWhereClauseParameterAttribute;
  LRelationAttribute: TRelationAttribute;
  LJoinAttribute: TJoinAttribute;
  LSourceTableOrAlias: String;
begin
  if AAttribute is TWhereClauseParameterAttribute then
  begin
    LWhereClauseParameterAttribute :=
      TWhereClauseParameterAttribute(AAttribute);
    FWhereParameters.Add(
      TTWhereParameterMap.Create(
        LWhereClauseParameterAttribute.Name,
        LWhereClauseParameterAttribute.DataType,
        LWhereClauseParameterAttribute.Size,
        LWhereClauseParameterAttribute.Value))
  end
  else if AAttribute is TRelationAttribute then
  begin
    LRelationAttribute := TRelationAttribute(AAttribute);
    FRelations.Add(
      TTRelationMap.Create(
        LRelationAttribute.TableName,
        LRelationAttribute.ColumnName,
        LRelationAttribute.IsCascade))
  end
  else if AAttribute is TJoinAttribute then
  begin
    LJoinAttribute := TJoinAttribute(AAttribute);
    LSourceTableOrAlias := LJoinAttribute.SourceTableOrAlias;
    if LSourceTableOrAlias.IsEmpty then
      LSourceTableOrAlias := FName;
    FJoins.Add(
      LJoinAttribute.JoinKind,
      LJoinAttribute.TableName,
      LJoinAttribute.Alias,
      LSourceTableOrAlias,
      LJoinAttribute.SourceColumnName,
      LJoinAttribute.TargetColumnName);
  end
  else if AAttribute is TEventAttribute then
    FEvents.SetEvent(TEventAttribute(AAttribute));
end;

procedure TTTableMap.InitializeTable(const AType: TRttiType);
var
  LAttribute: TCustomAttribute;
begin
  for LAttribute in AType.GetInheritedAttributes do
    if not InitializeTableAttributes(LAttribute) then
      InitializeOtherAttributes(LAttribute);
end;

procedure TTTableMap.InitializeColumns(const AType: TRttiType);
var
  LObject: TRttiObject;
begin
  for LObject in AType.GetFields do
    SearchColumnAttribute(LObject);
  for LObject in AType.GetProperties do
    SearchColumnAttribute(LObject);
end;

procedure TTTableMap.InitializeValidators(const AType: TRttiType);
var
  LMethod: TRttiMethod;
  LAttribute: TValidatorAttribute;
begin
  for LMethod in AType.GetMethods do
  begin
    LAttribute := LMethod.GetAttribute<TValidatorAttribute>;
    if Assigned(LAttribute) then
      FValidators.Add(TTValidatorMap.Create(LMethod));
  end;
end;

procedure TTTableMap.InitializeEvents(const AType: TRttiType);
var
  LMethod: TRttiMethod;
  LParameters: TArray<TRttiParameter>;
  LAttribute: TCustomAttribute;
  LEventMethodAttribute: TEventMethodAttribute;
begin
  for LMethod in AType.GetMethods do
  begin
    LParameters := LMethod.GetParameters;
    if Length(LParameters) = 0 then
    begin
      for LAttribute in LMethod.GetAttributes do
        if LAttribute is TEventMethodAttribute then
        begin
          LEventMethodAttribute := TEventMethodAttribute(LAttribute);
          FEventMethods.Add(LEventMethodAttribute.EventMethodType, LMethod);
        end;
    end;
  end;
end;

function TTTableMap.CreateColumnMap(
  const ATableName: String;
  const AName: String;
  const AObject: TRttiObject): TTColumnMap;
begin
  if ATableName.IsEmpty then
  begin
    if AObject is TRttiField then
      result := TTColumnMap.Create(AName, TRttiField(AObject))
    else if AObject is TRttiProperty then
      result := TTColumnMap.Create(AName, TRttiProperty(AObject))
    else
      raise ETException.Create(
        TTLanguage.Instance.Translate(SInvalidRttiObjectType));
  end
  else
  begin
    if AObject is TRttiField then
      result := TTColumnMap.Create(ATableName, AName, TRttiField(AObject))
    else if AObject is TRttiProperty then
      result := TTColumnMap.Create(ATableName, AName, TRttiProperty(AObject))
    else
      raise ETException.Create(
        TTLanguage.Instance.Translate(SInvalidRttiObjectType));
  end;
end;

function TTTableMap.CreateDetailColumnMap(
  const AName: String;
  const ADetailName: String;
  const AObject: TRttiObject): TTDetailColumnMap;
begin
  if AObject is TRttiField then
    result := TTDetailColumnMap.Create(
      AName, ADetailName, TRttiField(AObject))
  else if AObject is TRttiProperty then
    result := TTDetailColumnMap.Create(
      AName, ADetailName, TRttiProperty(AObject))
  else
    raise ETException.Create(
      TTLanguage.Instance.Translate(SInvalidRttiObjectType));
end;

class function TTTableMap.MemberName(const AObject: TRttiObject): String;
begin
  if AObject is TRttiMember then
    result := TRttiMember(AObject).Name
  else
    result := String.Empty;
end;

procedure TTTableMap.CheckColumnAttributes(const AObject: TRttiObject);
var
  LAttribute: TCustomAttribute;
  LIsColumn: Boolean;
  LIsDetailColumn: Boolean;
begin
  LIsColumn := False;
  LIsDetailColumn := False;
  for LAttribute in AObject.GetAttributes do
  begin
    LIsColumn := LIsColumn or (LAttribute is TColumnAttribute);
    LIsDetailColumn := LIsDetailColumn or
      (LAttribute is TDetailColumnAttribute);
  end;

  if LIsColumn and LIsDetailColumn then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SColumnAndDetailColumn), [
        MemberName(AObject)]);
end;

procedure TTTableMap.SearchColumnAttribute(const AObject: TRttiObject);
var
  LAttribute: TCustomAttribute;
  LColumnMap: TTColumnMap;
begin
  CheckColumnAttributes(AObject);
  for LAttribute in AObject.GetAttributes do
    if LAttribute is TColumnAttribute then
    begin
      LColumnMap := CreateColumnMap(
        TColumnAttribute(LAttribute).TableName,
        TColumnAttribute(LAttribute).Name,
        AObject);
      FColumns.Add(LColumnMap);
      InitializePrimaryKey(AObject, LColumnMap);
      InitializeVersionColumn(AObject, LColumnMap);
      InitializeChangeTrackingColumn(AObject, LColumnMap);
      Break;
    end
    else if LAttribute is TDetailColumnAttribute then
    begin
      FDetailColumns.Add(
        CreateDetailColumnMap(
          TDetailColumnAttribute(LAttribute).Name,
          TDetailColumnAttribute(LAttribute).DetailName,
          AObject));
      Break;
    end;
end;

procedure TTTableMap.InitializePrimaryKey(
  const AObject: TRttiObject; const AColumnMap: TTColumnMap);
var
  LAttribute: TCustomAttribute;
begin
  for LAttribute in AObject.GetAttributes do
    if LAttribute is TPrimaryKeyAttribute then
    begin
      if Assigned(FPrimaryKey) then
        raise ETException.Create(
          TTLanguage.Instance.Translate(SDuplicatePrimaryKeyAttribute));
      FPrimaryKey := AColumnMap;
      Break;
    end;
end;

procedure TTTableMap.InitializeVersionColumn(
  const AObject: TRttiObject; const AColumnMap: TTColumnMap);
var
  LAttribute: TCustomAttribute;
begin
  for LAttribute in AObject.GetAttributes do
    if LAttribute is TVersionColumnAttribute then
    begin
      if Assigned(FVersionColumn) then
        raise ETException.Create(
          TTLanguage.Instance.Translate(SDuplicateVersionColumnAttribute));
      FVersionColumn := AColumnMap;
      Break;
    end;
end;

procedure TTTableMap.CheckChangeTrackingAttribute(
  const AAttribute: TCustomAttribute;
  const AAttributeClassAt: TClass;
  const AAttributeClassBy: TClass;
  const AChangeTrackingMap: TTChangeTrackingMap;
  const AColumnMap: TTColumnMap);
begin
  if AAttribute.ClassType = AAttributeClassAt then
    AChangeTrackingMap.SetChangedAt(AColumnMap)
  else if AAttribute.ClassType = AAttributeClassBy then
    AChangeTrackingMap.SetChangedBy(AColumnMap);
end;

procedure TTTableMap.InitializeChangeTrackingColumn(
  const AObject: TRttiObject; const AColumnMap: TTColumnMap);
var
  LAttribute: TCustomAttribute;
begin
  for LAttribute in AObject.GetAttributes do
  begin
    CheckChangeTrackingAttribute(
      LAttribute,
      TCreatedAtAttribute,
      TCreatedByAttribute,
      FColumns.CreatedChangeTracking,
      AColumnMap);

    CheckChangeTrackingAttribute(
      LAttribute,
      TUpdatedAtAttribute,
      TUpdatedByAttribute,
      FColumns.UpdatedChangeTracking,
      AColumnMap);

    CheckChangeTrackingAttribute(
      LAttribute,
      TDeletedAtAttribute,
      TDeletedByAttribute,
      FColumns.DeletedChangeTracking,
      AColumnMap)
  end;
end;

procedure TTTableMap.CheckKeyColumn(
  const AColumnMap: TTColumnMap; const ADescription: String);
var
  LTracked: TTColumnMap;
begin
  for LTracked in FColumns.ChangeTrackingColumns do
    if Assigned(AColumnMap) and Assigned(LTracked) and
      TTIdentifier.Same(AColumnMap.LookupName, LTracked.LookupName) then
      raise ETException.CreateFmt(
        TTLanguage.Instance.Translate(SKeyColumnWithChangeTracking), [
          AColumnMap.Name, ADescription]);
end;

procedure TTTableMap.CheckKeyColumns;
begin
  if Assigned(FPrimaryKey) and Assigned(FVersionColumn) and
    TTIdentifier.Same(FPrimaryKey.LookupName, FVersionColumn.LookupName) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SPrimaryKeyIsVersionColumn), [
        FPrimaryKey.Name]);

  CheckKeyColumn(FPrimaryKey, 'primary key');
  CheckKeyColumn(FVersionColumn, 'version column');
  CheckPrimaryKeyType;
end;

procedure TTTableMap.CheckPrimaryKeyType;
var
  LMember: TTRttiMember;
begin
  if Assigned(FPrimaryKey) and Assigned(FPrimaryKey.Member) then
  begin
    LMember := FPrimaryKey.Member;
    if not IsPrimaryKeyType(LMember.RttiType) then
      raise ETException.CreateFmt(
        TTLanguage.Instance.Translate(SInvalidPrimaryKeyType), [
          String(FTypeInfo.Name), LMember.Name, LMember.RttiType.Name]);
  end;
end;

function TTTableMap.IsPrimaryKeyType(const AType: TRttiType): Boolean;
var
  LOrdinal: TRttiOrdinalType;
begin
  result := AType.TypeKind = TTypeKind.tkInteger;
  if result then
  begin
    LOrdinal := TRttiOrdinalType(AType);
    result := (LOrdinal.OrdType = TOrdType.otSLong) and
      (LOrdinal.MinValue = Low(TTPrimaryKey)) and
      (LOrdinal.MaxValue = High(TTPrimaryKey));
  end;
end;

procedure TTTableMap.CheckDeletedChangeTracking;
var
  LDeleted: TTChangeTrackingMap;
begin
  LDeleted := FColumns.DeletedChangeTracking;
  if Assigned(LDeleted.ChangedBy) and (not Assigned(LDeleted.ChangedAt)) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SDeletedByWithoutDeletedAt), [
        LDeleted.ChangedBy.Name]);
end;

{ TTMapper }

class constructor TTMapper.ClassCreate;
begin
  FInstance := TTMapper.Create;
end;

class destructor TTMapper.ClassDestroy;
begin
  FInstance.Free;
  FInstance := nil;
end;

constructor TTMapper.Create;
begin
  inherited Create;
  FContext := TRttiContext.Create;
end;

destructor TTMapper.Destroy;
begin
  FContext.Free;
  inherited Destroy;
end;

function TTMapper.CreateObject(const ATypeInfo: PTypeInfo): TTTableMap;
begin
  result := TTTableMap.Create(FContext, ATypeInfo);
end;

function TTMapper.Load<T>: TTTableMap;
begin
  result := Load(TTFactory.Instance.GetType<T>());
end;

function TTMapper.Load(const ATypeInfo: PTypeInfo): TTTableMap;
begin
  result := GetValueOrCreate(ATypeInfo);
end;

end.
