(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Rtti;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Generics.Collections,
  System.TypInfo,
  System.Rtti,

  Trysil.Consts,
  Trysil.Classes,
  Trysil.Types,
  Trysil.Exceptions,
  Trysil.Sync,
  Trysil.Factory;

type

{ TTValue }

  TTValue = TValue;

{ TTNullableMethodCache }

  TTNullableMethodCache = class abstract
  strict private
    FLock: TTMultiReadExclusiveWriteLock;
    FContext: TRttiContext;
    FCache: TDictionary<PTypeInfo, TRttiMethod>;

    procedure RaiseInvalidNullableType;
    function GetMethod(
      const ATypeInfo: PTypeInfo; out AMethod: TRttiMethod): Boolean;
    function SearchMethod(const ATypeInfo: PTypeInfo): TRttiMethod;
  strict protected
    function GetMethodName: String; virtual; abstract;
    function DoGetMethod(const ATypeInfo: PTypeInfo): TRttiMethod;
  public
    constructor Create;
    destructor Destroy; override;
  end;

{ TTIsNullCache }

  TTIsNullCache = class(TTNullableMethodCache)
  strict private
    class var FInstance: TTIsNullCache;
    class constructor ClassCreate;
    class destructor ClassDestroy;
  strict protected
    function GetMethodName: String; override;
  public
    function GetIsNull(const ATypeInfo: PTypeInfo): TRttiMethod;

    class property Instance: TTIsNullCache read FInstance;
  end;

{ TTValueOrDefaultCache }

  TTValueOrDefaultCache = class(TTNullableMethodCache)
  strict private
    class var FInstance: TTValueOrDefaultCache;
    class constructor ClassCreate;
    class destructor ClassDestroy;
  strict protected
    function GetMethodName: String; override;
  public
    function GetValueOrDefault(const ATypeInfo: PTypeInfo): TRttiMethod;

    class property Instance: TTValueOrDefaultCache read FInstance;
  end;

{ TTValueHelper }

  TTValueHelper = record helper for TValue
  strict private
    function GetIsNull: Boolean;
    function GetIsNullable: Boolean;
    function ExecuteGetValueOrDefault(const AMethod: TRttiMethod): String;
  public
    function NullableValueToString: String;
    function NullableValue: TValue;

    property IsNull: Boolean read GetIsNull;
    property IsNullable: Boolean read GetIsNullable;
  end;

{$IF CompilerVersion < 35} // Delphi 11 Alexandria

{ TTRttiObjectHelper }

  TTRttiObjectHelper = class helper for TRttiObject
  public
    function GetAttribute<T: TCustomAttribute>(): T;
  end;

{$ENDIF}

{ TTRttiTypeHelper }

  TTRttiTypeHelper = class helper for TRttiType
  strict private
    function SearchAttribute<T: TCustomAttribute>(const AType: TRttiType): T;
    procedure SearchAttributes(
      const AType: TRttiType; const AList: TList<TCustomAttribute>);
  public
    function GetInheritedAttribute<T: TCustomAttribute>(): T;
    function GetInheritedAttributes: TArray<TCustomAttribute>;
  end;

{ TTRtti }

  TTRtti = class
  strict private
    class var FHasPackages: Boolean;

    class constructor ClassCreate;

    class function GetHasPackages: Boolean;
    class function IsSameType(
      const AClass: TClass; const AType: TRttiType): Boolean; overload;
  public
    class function IsSameType(
      const ATypeInfo: PTypeInfo; const AType: TRttiType): Boolean; overload;
    class function InheritsFrom(
      const AObject: TObject; const AType: TRttiType): Boolean; overload;
    class function InheritsFrom(
      const AObject: TObject; const AClass: TClass): Boolean; overload;
  end;

{ TTRttiMember }

  TTRttiMember = class abstract
  strict protected
    FName: String;
    FTypeInfo: PTypeInfo;
    FIsClass: Boolean;
    FIsNullable: Boolean;
    FRttiType: TRttiType;

    function InternalCreateObject(
      const AContext: TObject;
      const AColumnName: String): TTValue;
    procedure SetID(const AObject: TObject; const AID: TTValue);

    function GetIsNullable: Boolean;

    function GetAttributes: TArray<TCustomAttribute>; virtual; abstract;
  public
    constructor Create(const AName: String);

    function NeedCreateObject(
      const AValue: TTValue; const AIsLazy: Boolean): Boolean;
    function CreateObject(
      const AInstance: TObject;
      const AContext: TObject;
      const AColumnName: String;
      const AValue: TTValue): TObject;

    function GetValueFromObject(const AInstance: TObject): TTValue;

    function GetValue(const AInstance: TObject): TTValue; virtual; abstract;
    procedure SetValue(
      const AInstance: TObject; const AValue: TTValue); virtual; abstract;

    procedure CloneLazyID(const AClone: TObject; const AOriginal: TObject);

    function GetAttribute<T: TCustomAttribute>: T;
    function AttributeNames: TArray<String>;

    property Name: String read FName;
    property RttiType: TRttiType read FRttiType;
    property IsClass: Boolean read FIsClass;
    property IsNullable: Boolean read GetIsNullable;
  end;

{ TTRttiField }

  TTRttiField = class(TTRttiMember)
  strict private
    FRttiField: TRttiField;
  strict protected
    function GetAttributes: TArray<TCustomAttribute>; override;
  public
    constructor Create(const ARttiField: TRttiField);

    function GetValue(const AInstance: TObject): TTValue; override;
    procedure SetValue(
      const AInstance: TObject; const AValue: TTValue); override;
  end;

{ TTRttiProperty }

  TTRttiProperty = class(TTRttiMember)
  strict private
    FRttiProperty: TRttiProperty;
  strict protected
    function GetAttributes: TArray<TCustomAttribute>; override;
  public
    constructor Create(const ARttiProperty: TRttiProperty);

    function GetValue(const AInstance: TObject): TTValue; override;
    procedure SetValue(
      const AInstance: TObject; const AValue: TTValue); override;
  end;

{ TTRttiLazy }

  TTRttiLazy = class
  strict protected
    FObject: TObject;
    FContext: TRttiContext;

    FType: TRttiType;
    FID: TRttiField;
    FIDProperty: TRttiProperty;
    FProperty: TRttiProperty;

    procedure SearchType;
    procedure SearchProperty;
    procedure SearchID;

    function GetObjectValue: TObject;
    function GetID: TTPrimaryKey;
    procedure SetID(const AValue: TTPrimaryKey);
  strict private
    class function CheckTypeName(const AType: TRttiType): Boolean;
  public
    constructor Create(const AObject: TObject);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    property ObjectValue: TObject read GetObjectValue;
    property ID: TTPrimaryKey read GetID write SetID;

    class function IsLazy(const AObject: TObject): Boolean;
    class function IsLazyType(const AType: TRttiType): Boolean;
  end;

{ TTRttiGenericList }

  TTRttiGenericList = class
  strict private
    FObject: TObject;
    FContext: TRttiContext;

    FType: TRttiType;
    FGenericType: TRttiType;
    FGenericConstructor: TRttiMethod;
    FClear: TRttiMethod;
    FAdd: TRttiMethod;
    FToArray: TRttiMethod;

    procedure RaiseNotAList;

    procedure SearchGenericType;
    procedure SearchGenericConstructor;
    procedure SearchClearMethod;
    procedure SearchAddMethod;
    function GetGenericTypeInfo: PTypeInfo;
  public
    constructor Create(const AObject: TObject);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    function CreateObject: TObject;
    procedure Clear;
    procedure Add(const AObject: TObject);
    function GetItems: TArray<TObject>;

    property GenericTypeInfo: PTypeInfo read GetGenericTypeInfo;
  end;

{ TTRttiEntity<T> }

  TTRttiEntity<T: class> = class
  strict private
    FContext: TRttiContext;
    FType: TRttiType;
    FDefaultConstructor: TRttiMethod;
    FContextConstructor: TRttiMethod;
    FResolvedContext: TObject;
    FContextResolved: Boolean;

    function SearchConstructor: TRttiMethod; overload;
    function GetDefaultConstructor: TRttiMethod;
    function InternalCreateEntity(): T; overload;

    function SearchConstructor(const AContext: TObject): TRttiMethod; overload;
    function GetContextConstructor(const AContext: TObject): TRttiMethod;
    function InternalCreateEntity(const AContext: TObject): T; overload;
  public
    constructor Create;
    destructor Destroy; override;

    function CreateEntity(const AContext: TObject): T;
  end;

implementation

{ TTNullableMethodCache }

constructor TTNullableMethodCache.Create;
begin
  inherited Create;
  FLock := TTMultiReadExclusiveWriteLock.Create;
  FContext := TRttiContext.Create;
  FCache := TDictionary<PTypeInfo, TRttiMethod>.Create;
end;

destructor TTNullableMethodCache.Destroy;
begin
  FCache.Free;
  FContext.Free;
  FLock.Free;
  inherited Destroy;
end;

procedure TTNullableMethodCache.RaiseInvalidNullableType;
begin
  raise ETException.Create(
    TTLanguage.Instance.Translate(SInvalidNullableType));
end;

function TTNullableMethodCache.GetMethod(
  const ATypeInfo: PTypeInfo; out AMethod: TRttiMethod): Boolean;
begin
  FLock.BeginRead;
  try
    result := FCache.TryGetValue(ATypeInfo, AMethod);
  finally
    FLock.EndRead;
  end;
end;

function TTNullableMethodCache.SearchMethod(
  const ATypeInfo: PTypeInfo): TRttiMethod;
var
  LType: TRttiType;
  LMethod: TRttiMethod;
begin
  FLock.BeginWrite;
  try
    if not FCache.TryGetValue(ATypeInfo, result) then
    begin
      LType := FContext.GetType(ATypeInfo);
      if not Assigned(LType) then
        RaiseInvalidNullableType;

      for LMethod in LType.GetMethods(GetMethodName()) do
        if Length(LMethod.GetParameters) = 0 then
        begin
          result := LMethod;
          Break;
        end;

      if not Assigned(result) then
        RaiseInvalidNullableType;

      FCache.Add(ATypeInfo, result);
    end;
  finally
    FLock.EndWrite;
  end;
end;

function TTNullableMethodCache.DoGetMethod(
  const ATypeInfo: PTypeInfo): TRttiMethod;
begin
  if not GetMethod(ATypeInfo, result) then
    result := SearchMethod(ATypeInfo);
end;

{ TTIsNullCache }

class constructor TTIsNullCache.ClassCreate;
begin
  FInstance := TTIsNullCache.Create;
end;

class destructor TTIsNullCache.ClassDestroy;
begin
  FInstance.Free;
  FInstance := nil;
end;

function TTIsNullCache.GetMethodName: String;
begin
  result := 'GetIsNull';
end;

function TTIsNullCache.GetIsNull(const ATypeInfo: PTypeInfo): TRttiMethod;
begin
  result := DoGetMethod(ATypeInfo);
end;

{ TTValueOrDefaultCache }

class constructor TTValueOrDefaultCache.ClassCreate;
begin
  FInstance := TTValueOrDefaultCache.Create;
end;

class destructor TTValueOrDefaultCache.ClassDestroy;
begin
  FInstance.Free;
  FInstance := nil;
end;

function TTValueOrDefaultCache.GetMethodName: String;
begin
  result := 'GetValueOrDefault';
end;

function TTValueOrDefaultCache.GetValueOrDefault(
  const ATypeInfo: PTypeInfo): TRttiMethod;
begin
  result := DoGetMethod(ATypeInfo);
end;

{ TTValueHelper }

function TTValueHelper.GetIsNullable: Boolean;
begin
  result := String(Self.TypeInfo.Name).StartsWith('TTNullable<');
end;

function TTValueHelper.GetIsNull: Boolean;
var
  LMethod: TRttiMethod;
  LResult: TValue;
begin
  if not Self.IsNullable then
    result := False
  else
  begin
    LMethod := TTIsNullCache.Instance.GetIsNull(Self.TypeInfo);
    LResult := LMethod.Invoke(Self, []);
    result := LResult.AsType<Boolean>();
  end;
end;

function TTValueHelper.ExecuteGetValueOrDefault(
  const AMethod: TRttiMethod): String;
var
  LResult: TValue;
begin
  LResult := AMethod.Invoke(Self, []);
  if LResult.TypeInfo = System.TypeInfo(TDateTime) then
    result := DateToStr(LResult.AsType<TDateTime>())
  else
    result := LResult.ToString();
end;

function TTValueHelper.NullableValueToString: String;
var
  LMethod: TRttiMethod;
begin
  LMethod := TTValueOrDefaultCache.Instance.GetValueOrDefault(Self.TypeInfo);
  result := ExecuteGetValueOrDefault(LMethod);
end;

function TTValueHelper.NullableValue: TValue;
var
  LMethod: TRttiMethod;
begin
  LMethod := TTValueOrDefaultCache.Instance.GetValueOrDefault(Self.TypeInfo);
  result := LMethod.Invoke(Self, []);
end;

{$IF CompilerVersion < 35} // Delphi 11 Alexandria

{ TTRttiObjectHelper }

function TTRttiObjectHelper.GetAttribute<T>(): T;
var
  LAttribute: TCustomAttribute;
begin
  result := nil;
  for LAttribute in Self.GetAttributes do
    if LAttribute is T then
    begin
      result := T(LAttribute);
      Break;
    end;
end;

{$ENDIF}

{ TTRttiTypeHelper }

function TTRttiTypeHelper.SearchAttribute<T>(const AType: TRttiType): T;
var
  LParent: TRttiType;
begin
  result := AType.GetAttribute<T>();
  if not Assigned(result) then
  begin
    LParent := AType.BaseType;
    if Assigned(LParent) then
      result := SearchAttribute<T>(LParent);
  end;
end;

function TTRttiTypeHelper.GetInheritedAttribute<T>(): T;
begin
  result := SearchAttribute<T>(Self);
end;

procedure TTRttiTypeHelper.SearchAttributes(
  const AType: TRttiType; const AList: TList<TCustomAttribute>);
var
  LParent: TRttiType;
  LAttribute: TCustomAttribute;
begin
  LParent := AType.BaseType;
  if Assigned(LParent) then
    SearchAttributes(LParent, AList);

  for LAttribute in AType.GetAttributes do
    AList.Add(LAttribute);
end;

function TTRttiTypeHelper.GetInheritedAttributes: TArray<TCustomAttribute>;
var
  LResult: TList<TCustomAttribute>;
begin
  LResult := TList<TCustomAttribute>.Create;
  try
    SearchAttributes(Self, LResult);
    result := LResult.ToArray;
  finally
    LResult.Free;
  end;
end;

{ TTRtti }

class constructor TTRtti.ClassCreate;
begin
  FHasPackages := GetHasPackages;
end;

class function TTRtti.GetHasPackages: Boolean;
var
  LContext: TRttiContext;
  LPackages: TArray<TRttiPackage>;
begin
  LContext := TRttiContext.Create;
  try
    LPackages := LContext.GetPackages;
    result := Length(LPackages) > 1;
  finally
    LContext.Free;
  end;
end;

class function TTRtti.IsSameType(
  const AClass: TClass; const AType: TRttiType): Boolean;
begin
  // RTTI, Package & Generics
  if FHasPackages then
    result := TTIdentifier.Same(
      AClass.QualifiedClassName, AType.QualifiedName)
  else
    result := AClass.ClassInfo = AType.Handle;
end;

class function TTRtti.IsSameType(
  const ATypeInfo: PTypeInfo; const AType: TRttiType): Boolean;
begin
  // RTTI, Package & Generics
  if FHasPackages then
    result := TTIdentifier.Same(String(ATypeInfo.Name), AType.Name)
  else
    result := ATypeInfo = AType.Handle;
end;

class function TTRtti.InheritsFrom(
  const AObject: TObject; const AType: TRttiType): Boolean;
var
  LClass: TClass;
begin
  result := False;
  if Assigned(AObject) then
  begin
    LClass := AObject.ClassType;
    result := IsSameType(LClass, AType);
    while not result do
    begin
      LClass := LClass.ClassParent;
      if not Assigned(LClass) then
        Break;
      result := IsSameType(LClass, AType);
    end;
  end;
end;

class function TTRtti.InheritsFrom(
  const AObject: TObject; const AClass: TClass): Boolean;
var
  LContext: TRttiContext;
begin
  LContext := TRttiContext.Create;
  try
    result := InheritsFrom(AObject, LContext.GetType(AClass));
  finally
    LContext.Free;
  end;
end;

{ TTRttiMember }

constructor TTRttiMember.Create(const AName: String);
begin
  inherited Create;
  FName := AName;
end;

function TTRttiMember.InternalCreateObject(
  const AContext: TObject;
  const AColumnName: String): TTValue;
var
  LMethod: TRttiMethod;
  LParameters: TArray<TRttiParameter>;
  LIsValid: Boolean;
  LParams: TArray<TTValue>;
begin
  for LMethod in FRttiType.GetMethods do
    if LMethod.IsConstructor then
    begin
      LParameters := LMethod.GetParameters;
      LIsValid := Length(LParameters) = 2;
      if LIsValid then
        LIsValid :=
          TTRtti.InheritsFrom(AContext, LParameters[0].ParamType) and
          (LParameters[1].ParamType.Handle = TypeInfo(String));

      if LIsValid then
      begin
        SetLength(LParams, 2);
        LParams[0] := TTValue.From<TObject>(AContext);
        LParams[1] := TTValue.From<String>(AColumnName);
        result := LMethod.Invoke(FRttiType.AsInstance.MetaclassType, LParams);
        Break;
      end;
    end;
end;

procedure TTRttiMember.SetID(const AObject: TObject; const AID: TTValue);
var
  LContext: TRttiContext;
  LType: TRttiType;
  LProperty: TRttiProperty;
begin
  LContext := TRttiContext.Create;
  try
    LType := LContext.GetType(AObject.ClassType.ClassInfo);
    LProperty := LType.GetProperty('ID');
    if Assigned(LProperty) and LProperty.IsWritable then
      LProperty.SetValue(AObject, AID);
  finally
    LContext.Free;
  end;
end;

procedure TTRttiMember.CloneLazyID(
  const AClone: TObject; const AOriginal: TObject);
var
  LValue1, LValue2: TTValue;
  LObject1, LObject2: TObject;
  LContext: TRttiContext;
  LType: TRttiType;
  LProperty: TRttiProperty;
begin
  if AClone.ClassType = AOriginal.ClassType then
  begin
    LValue1 := GetValue(AClone);
    LObject1 := nil;
    if LValue1.IsType<TObject>() then
      LObject1 := LValue1.AsType<TObject>();

    LValue2 := GetValue(AOriginal);
    LObject2 := nil;
    if LValue2.IsType<TObject>() then
      LObject2 := LValue2.AsType<TObject>();

    if Assigned(LObject1) and
      Assigned(LObject2) and
      (LObject1.ClassType = LObject2.ClassType) then
    begin
      LContext := TRttiContext.Create;
      try
        LType := LContext.GetType(LObject1.ClassType.ClassInfo);
        LProperty := LType.GetProperty('ID');
        if Assigned(LProperty) then
          LProperty.SetValue(LObject1, LProperty.GetValue(LObject2));
      finally
        LContext.Free;
      end;
    end;
  end;
end;

function TTRttiMember.NeedCreateObject(
  const AValue: TTValue; const AIsLazy: Boolean): Boolean;
begin
  result := AValue.IsEmpty;
  if result then
    result := AIsLazy;
end;

function TTRttiMember.CreateObject(
  const AInstance: TObject;
  const AContext: TObject;
  const AColumnName: String;
  const AValue: TTValue): TObject;
var
  LIsLazy: Boolean;
  LValue: TTValue;
begin
  result := nil;
  LIsLazy := TTRttiLazy.IsLazyType(FRttiType);
  LValue := GetValue(AInstance);
  if NeedCreateObject(LValue, LIsLazy) then
  begin
    LValue := InternalCreateObject(AContext, AColumnName);
    SetValue(AInstance, LValue);
    if LValue.IsType<TObject>() then
      result := LValue.AsType<TObject>();
  end;

  if LValue.IsType<TObject>() then
    SetID(LValue.AsType<TObject>(), AValue);

  if (not LIsLazy) and (not Assigned(result)) and LValue.IsType<TObject>() then
    result := LValue.AsType<TObject>();
end;

function TTRttiMember.GetValueFromObject(const AInstance: TObject): TTValue;
var
  LPropertyID: TRttiProperty;
begin
  LPropertyID := FRttiType.GetProperty('ID');
  if not Assigned(LPropertyID) then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SPropertyIDNotFound));
  result := LPropertyID.GetValue(AInstance);
end;

function TTRttiMember.GetIsNullable: Boolean;
begin
  result := FIsNullable;
end;

function TTRttiMember.AttributeNames: TArray<String>;
var
  LAttribute: TCustomAttribute;
  LClass: TClass;
  LNames: TList<String>;
begin
  LNames := TList<String>.Create;
  try
    for LAttribute in GetAttributes do
    begin
      LClass := LAttribute.ClassType;
      while Assigned(LClass) and LClass.InheritsFrom(TCustomAttribute) do
      begin
        if not LNames.Contains(LClass.QualifiedClassName) then
          LNames.Add(LClass.QualifiedClassName);
        LClass := LClass.ClassParent;
      end;
    end;
    result := LNames.ToArray;
  finally
    LNames.Free;
  end;
end;

function TTRttiMember.GetAttribute<T>: T;
var
  LAttribute: TCustomAttribute;
begin
  result := nil;
  for LAttribute in GetAttributes do
    if LAttribute is T then
    begin
      result := T(LAttribute);
      Break;
    end;
end;

{ TTRttiField }

constructor TTRttiField.Create(const ARttiField: TRttiField);
begin
  inherited Create(ARttiField.Name);
  FTypeInfo := ARttiField.FieldType.Handle;
  FRttiField := ARttiField;
  FRttiType := FRttiField.FieldType;
  FIsClass := (FRttiType.TypeKind = TTypeKind.tkClass);
  FIsNullable := String(FTypeInfo.Name).StartsWith('TTNullable<');
end;

function TTRttiField.GetValue(const AInstance: TObject): TTValue;
begin
  result := FRttiField.GetValue(AInstance);
end;

procedure TTRttiField.SetValue(const AInstance: TObject; const AValue: TTValue);
var
  LValue: TTValue;
begin
  if FRttiField.FieldType.TypeKind = TTypeKind.tkEnumeration then
    LValue := TValue.FromOrdinal(FRttiField.FieldType.Handle, AValue.AsOrdinal)
  else
    LValue := AValue;

  FRttiField.SetValue(AInstance, LValue);
end;

function TTRttiField.GetAttributes: TArray<TCustomAttribute>;
begin
  result := FRttiField.GetAttributes;
end;

{ TTRttiProperty }

constructor TTRttiProperty.Create(const ARttiProperty: TRttiProperty);
begin
  inherited Create(ARttiProperty.Name);
  FTypeInfo := ARttiProperty.PropertyType.Handle;
  FRttiProperty := ARttiProperty;
  FRttiType := FRttiProperty.PropertyType;
  FIsClass := (FRttiType.TypeKind = TTypeKind.tkClass);
  FIsNullable := String(FTypeInfo.Name).StartsWith('TTNullable<');
end;

function TTRttiProperty.GetValue(const AInstance: TObject): TTValue;
begin
  result := FRttiProperty.GetValue(AInstance);
end;

procedure TTRttiProperty.SetValue(
  const AInstance: TObject; const AValue: TTValue);
var
  LValue: TTValue;
begin
  if FRttiProperty.PropertyType.TypeKind = TTypeKind.tkEnumeration then
    LValue := TValue.FromOrdinal(
      FRttiProperty.PropertyType.Handle, AValue.AsOrdinal)
  else
    LValue := AValue;

  FRttiProperty.SetValue(AInstance, LValue);
end;

function TTRttiProperty.GetAttributes: TArray<TCustomAttribute>;
begin
  result := FRttiProperty.GetAttributes;
end;

{ TTRttiLazy }

constructor TTRttiLazy.Create(const AObject: TObject);
begin
  inherited Create;
  FObject := AObject;
  FContext := TRttiContext.Create;

  FType := nil;
  FProperty := nil;
  FID := nil;
  FIDProperty := nil;
end;

destructor TTRttiLazy.Destroy;
begin
  FContext.Free;
  inherited Destroy;
end;

procedure TTRttiLazy.AfterConstruction;
begin
  inherited AfterConstruction;
  if Assigned(FObject) then
  begin
    SearchType;
    if Assigned(FType) then
    begin
      SearchProperty;
      SearchID;
    end;
  end;
end;

procedure TTRttiLazy.SearchType;
var
  LType: TRttiType;
begin
  LType := FContext.GetType(FObject.ClassInfo);
  while not CheckTypeName(LType) do
  begin
    LType := LType.BaseType;
    if not Assigned(LType) then
      Break;
  end;

  if Assigned(LType) then
    FType := LType;
end;

procedure TTRttiLazy.SearchProperty;
begin
  if FType.Name.StartsWith('TTLazy<') then
    FProperty := FType.GetProperty('Entity')
  else if FType.Name.StartsWith('TTLazyList<') then
    FProperty := FType.GetProperty('List');
end;

procedure TTRttiLazy.SearchID;
begin
  FID := FType.GetField('FID');
  FIDProperty := FType.GetProperty('ID');
end;

function TTRttiLazy.GetObjectValue: TObject;
var
  LValue: TTValue;
begin
  result := nil;
  if Assigned(FObject) and Assigned(FProperty) then
  begin
    LValue := FProperty.GetValue(FObject);
    if LValue.IsObject then
      result := LValue.AsObject;
  end;
end;

function TTRttiLazy.GetID: TTPrimaryKey;
var
  LValue: TTValue;
begin
  result := 0;
  if Assigned(FObject) and Assigned(FID) then
  begin
    LValue := FID.GetValue(FObject);
    if LValue.IsType<TTPrimaryKey>() then
      result := LValue.AsType<TTPrimaryKey>();
  end;
end;

procedure TTRttiLazy.SetID(const AValue: TTPrimaryKey);
begin
  if Assigned(FObject) then
    if Assigned(FIDProperty) then
      FIDProperty.SetValue(FObject, TValue.From<TTPrimaryKey>(AValue))
    else if Assigned(FID) then
      FID.SetValue(FObject, AValue);
end;

class function TTRttiLazy.IsLazy(const AObject: TObject): Boolean;
var
  LContext: TRttiContext;
  LType: TRttiType;
begin
  result := False;
  if Assigned(AObject) then
  begin
    LContext := TRttiContext.Create;
    try
      LType := LContext.GetType(AObject.ClassInfo);
      result := IsLazyType(LType);
    finally
      LContext.Free;
    end;
  end;
end;

class function TTRttiLazy.IsLazyType(const AType: TRttiType): Boolean;
var
  LType: TRttiType;
begin
  LType := AType;
  while not CheckTypeName(LType) do
  begin
    LType := LType.BaseType;
    if not Assigned(LType) then
      Break;
  end;

  result := CheckTypeName(LType);
end;

class function TTRttiLazy.CheckTypeName(const AType: TRttiType): Boolean;
begin
  result := Assigned(AType) and (
    (AType.Name.StartsWith('TTAbstractLazy<')) or
    (AType.Name.StartsWith('TTLazy<')) or
    (AType.Name.StartsWith('TTLazyList<')));
end;

{ TTRttiGenericList }

constructor TTRttiGenericList.Create(const AObject: TObject);
begin
  inherited Create;
  FObject := AObject;
  FContext := TRttiContext.Create;

  FGenericType := nil;
  FGenericConstructor := nil;
  FClear := nil;
  FAdd := nil;
  FToArray := nil;
end;

destructor TTRttiGenericList.Destroy;
begin
  FContext.Free;
  inherited Destroy;
end;

procedure TTRttiGenericList.AfterConstruction;
begin
  inherited AfterConstruction;
  FType := FContext.GetType(FObject.ClassInfo);
  SearchGenericType;
  SearchGenericConstructor;
  SearchClearMethod;
  SearchAddMethod;
  FToArray := FType.GetMethod('ToArray');
end;

procedure TTRttiGenericList.RaiseNotAList;
begin
  raise ETException.CreateFmt(
    TTLanguage.Instance.Translate(STypeIsNotAList), [FObject.ClassName]);
end;

procedure TTRttiGenericList.SearchGenericType;
var
  LType: TRttiType;
  LNames: TArray<String>;
begin
  LType := FType;
  while not LType.Name.Contains('<') do
  begin
    LType := LType.BaseType;
    if not Assigned(LType) then
      Break;
  end;

  if not Assigned(LType) then
    RaiseNotAList;

  LNames := LType.Name.Split(['<', '>']);
  if Length(LNames) <> 3 then
    RaiseNotAList;

  FGenericType := FContext.FindType(LNames[1]);
  if not Assigned(FGenericType) then
    RaiseNotAList;
end;

procedure TTRttiGenericList.SearchGenericConstructor;
var
  LMethod: TRttiMethod;
  LParameters: TArray<TRttiParameter>;
begin
  for LMethod in FGenericType.GetMethods do
    if LMethod.IsConstructor then
    begin
      LParameters := LMethod.GetParameters;
      if Length(LParameters) = 0 then
      begin
        FGenericConstructor := LMethod;
        Break;
      end;
    end;

  if not Assigned(FGenericConstructor) then
    RaiseNotAList;
end;

procedure TTRttiGenericList.SearchClearMethod;
begin
  FClear := FType.GetMethod('Clear');
  if not Assigned(FClear) then
    RaiseNotAList;
end;

procedure TTRttiGenericList.SearchAddMethod;
begin
  FAdd := FType.GetMethod('Add');
  if not Assigned(FAdd) then
    RaiseNotAList;
end;

function TTRttiGenericList.GetGenericTypeInfo: PTypeInfo;
begin
  result := FGenericType.Handle;
end;

function TTRttiGenericList.CreateObject: TObject;
var
  LValue: TTValue;
begin
  result := nil;
  LValue := FGenericConstructor.Invoke(
    FGenericType.AsInstance.MetaclassType, []);
  if LValue.IsObject then
    result := LValue.AsObject;
end;

procedure TTRttiGenericList.Clear;
begin
  FClear.Invoke(FObject, []);
end;

procedure TTRttiGenericList.Add(const AObject: TObject);
begin
  FAdd.Invoke(FObject, [AObject]);
end;

function TTRttiGenericList.GetItems: TArray<TObject>;
var
  LValue: TTValue;
  LIndex: Integer;
begin
  if not Assigned(FToArray) then
    RaiseNotAList;
  LValue := FToArray.Invoke(FObject, []);
  SetLength(result, LValue.GetArrayLength);
  for LIndex := 0 to High(result) do
    result[LIndex] := LValue.GetArrayElement(LIndex).AsObject;
end;

{ TTRttiEntity<T> }

constructor TTRttiEntity<T>.Create;
begin
  inherited Create;
  FContext := TRttiContext.Create;
  FType := FContext.GetType(TTFactory.Instance.GetType<T>());
  FDefaultConstructor := nil;
  FContextConstructor := nil;
  FResolvedContext := nil;
  FContextResolved := False;
end;

destructor TTRttiEntity<T>.Destroy;
begin
  FContext.Free;
  inherited Destroy;
end;

function TTRttiEntity<T>.SearchConstructor: TRttiMethod;
var
  LMethod: TRttiMethod;
  LParameters: TArray<TRttiParameter>;
begin
  result := nil;
  for LMethod in FType.GetMethods do
    if LMethod.IsConstructor then
    begin
      LParameters := LMethod.GetParameters;
      if Length(LParameters) = 0 then
      begin
        result := LMethod;
        Break;
      end;
    end;

  if not Assigned(result) then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(STypeHasNotValidConstructor), [FType.Name]);
end;

function TTRttiEntity<T>.GetDefaultConstructor: TRttiMethod;
begin
  if not Assigned(FDefaultConstructor) then
    FDefaultConstructor := SearchConstructor;
  result := FDefaultConstructor;
end;

function TTRttiEntity<T>.InternalCreateEntity: T;
var
  LConstructor: TRttiMethod;
  LValue: TTValue;
begin
  result := nil;
  LConstructor := GetDefaultConstructor;
  LValue := LConstructor.Invoke(FType.AsInstance.MetaclassType, []);
  if LValue.IsType<T>() then
    result := LValue.AsType<T>();
end;

function TTRttiEntity<T>.SearchConstructor(
  const AContext: TObject): TRttiMethod;
var
  LMethod: TRttiMethod;
  LParameters: TArray<TRttiParameter>;
begin
  result := nil;
  for LMethod in FType.GetMethods do
    if LMethod.IsConstructor then
    begin
      LParameters := LMethod.GetParameters;
      if (Length(LParameters) = 1) and
        TTRtti.InheritsFrom(AContext, LParameters[0].ParamType) then
      begin
        result := LMethod;
        Break;
      end;
    end;
end;

function TTRttiEntity<T>.GetContextConstructor(
  const AContext: TObject): TRttiMethod;
begin
  if (not FContextResolved) or (FResolvedContext <> AContext) then
  begin
    FContextConstructor := SearchConstructor(AContext);
    FResolvedContext := AContext;
    FContextResolved := True;
  end;
  result := FContextConstructor;
end;

function TTRttiEntity<T>.InternalCreateEntity(const AContext: TObject): T;
var
  LConstructor: TRttiMethod;
  LValue: TTValue;
begin
  result := nil;
  LConstructor := GetContextConstructor(AContext);
  if Assigned(LConstructor) then
  begin
    LValue := LConstructor.Invoke(FType.AsInstance.MetaclassType, [AContext]);
    if LValue.IsType<T>() then
      result := LValue.AsType<T>();
  end;
end;

function TTRttiEntity<T>.CreateEntity(const AContext: TObject): T;
begin
  result := InternalCreateEntity(AContext);
  if not Assigned(result) then
    result := InternalCreateEntity;
end;

end.
