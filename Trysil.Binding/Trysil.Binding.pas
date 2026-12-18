(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Rtti,
  System.TypInfo,
  System.Generics.Collections,
  Trysil.Rtti,
  Trysil.Generics.Collections,

  Trysil.Binding.Attributes,
  Trysil.Binding.Converter,
  Trysil.Binding.Exceptions;

type

{ TTBindingItem }

  TTBindingItem = class abstract
  strict private
    FEntityPropertyName: String;
    FEntityProperty: TRttiProperty;
  public
    constructor Create(
      const AEntityPropertyName: String;
      const AEntityProperty: TRttiProperty);

    procedure Populate; virtual;
    procedure Apply(const AEntity: TObject); virtual; abstract;
    procedure Retrieve(const AEntity: TObject); virtual; abstract;

    property EntityPropertyName: String read FEntityPropertyName;
    property EntityProperty: TRttiProperty read FEntityProperty;
  end;

{ TTBindingPropertyItem }

  TTBindingPropertyItem = class(TTBindingItem)
  strict private
    FControl: TObject;
    FControlProperty: TRttiProperty;
    FConverter: TTBindingConverter;
    FIsNullable: Boolean;
    FControlIsString: Boolean;
    FNullableType: TRttiType;
    FNullableTypeInfo: PTypeInfo;
    FInnerField: TRttiField;
    FSetValueMethod: TRttiMethod;

    function InnerValue(const ANullable: TTValue): TTValue;
    function WrapValue(const AInner: TTValue): TTValue;
    function NullValue: TTValue;
    procedure ClearControl;
    procedure ApplyValue(const AValue: TTValue);
    procedure ApplyNullable(const AValue: TTValue);
    procedure RetrieveValue(const AEntity: TObject);
    procedure RetrieveNullable(const AEntity: TObject);
  public
    constructor Create(
      const AEntityPropertyName: String;
      const AEntityProperty: TRttiProperty;
      const AControl: TObject;
      const AControlProperty: TRttiProperty;
      const AConverter: TTBindingConverter;
      const ANullableType: TRttiType);
    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure Apply(const AEntity: TObject); override;
    procedure Retrieve(const AEntity: TObject); override;
  end;

{ TTBindingLookupItem }

  TTBindingLookupItem = class(TTBindingItem)
  strict private
    FContext: TRttiContext;
    FControl: TObject;
    FItemsProperty: TRttiProperty;
    FItemIndexProperty: TRttiProperty;
    FSourceList: TObject;
    FDisplayPropertyName: String;
    FKeyPropertyName: String;
    FKeys: TList<TTValue>;
    FIsObject: Boolean;

    function FindProperty(
      const AObject: TObject;
      const APropertyName: String): TRttiProperty;

    function GetItems: TStrings;
    function IsMatch(
      const AKey: TTValue; const AEntityValue: TTValue): Boolean;
    procedure EnumerateSourceList;
  public
    constructor Create(
      const AEntityPropertyName: String;
      const AEntityProperty: TRttiProperty;
      const AControl: TObject;
      const ASourceList: TObject;
      const ADisplayPropertyName: String;
      const AKeyPropertyName: String);
    destructor Destroy; override;

    procedure Populate; override;
    procedure Apply(const AEntity: TObject); override;
    procedure Retrieve(const AEntity: TObject); override;

    procedure UpdateSourceList(const ASourceList: TObject);
  end;

{ TTBinding }

  TTBinding = class
  strict private
    FContext: TRttiContext;
    FEntity: TObject;
    FContainer: TObject;
    FItems: TTObjectList<TTBindingItem>;

    function FindProperty(
      const AObject: TObject;
      const APropertyName: String): TRttiProperty;

    function FindLookupItem(
      const AEntityProperty: String): TTBindingLookupItem;

    function FieldObject(const AField: TRttiField): TObject;
    procedure ScanContainer;
    procedure ScanField(const AField: TRttiField);

    procedure AddLookup(
      const AEntityProperty: String;
      const AControl: TObject;
      const ASourceList: TObject;
      const ADisplayProperty: String;
      const AKeyProperty: String);
  public
    constructor Create(const AEntity: TObject); overload;
    constructor Create(
      const AEntity: TObject;
      const AContainer: TObject); overload;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure Bind(
      const AEntityProperty: String;
      const AControl: TObject;
      const AControlProperty: String); overload;

    procedure Bind(
      const AEntityProperty: String;
      const AControl: TObject;
      const AControlProperty: String;
      const AConverterClass: TTBindingConverterClass); overload;

    procedure BindLookup(
      const AEntityProperty: String;
      const AControl: TObject;
      const ASourceList: TObject;
      const ADisplayProperty: String;
      const AKeyProperty: String);

    procedure SetLookupSource(
      const AEntityProperty: String;
      const ASourceList: TObject);

    procedure Populate;
    procedure Apply;
    procedure Retrieve;

    procedure Repopulate(
      const AEntityProperty: String;
      const ASourceList: TObject);
  end;

implementation

{ TTBindingItem }

constructor TTBindingItem.Create(
  const AEntityPropertyName: String;
  const AEntityProperty: TRttiProperty);
begin
  inherited Create;
  FEntityPropertyName := AEntityPropertyName;
  FEntityProperty := AEntityProperty;
end;

procedure TTBindingItem.Populate;
begin
end;

{ TTBindingPropertyItem }

constructor TTBindingPropertyItem.Create(
  const AEntityPropertyName: String;
  const AEntityProperty: TRttiProperty;
  const AControl: TObject;
  const AControlProperty: TRttiProperty;
  const AConverter: TTBindingConverter;
  const ANullableType: TRttiType);
begin
  inherited Create(AEntityPropertyName, AEntityProperty);
  FControl := AControl;
  FControlProperty := AControlProperty;
  FConverter := AConverter;
  FNullableType := ANullableType;
  FIsNullable := Assigned(ANullableType);
end;

destructor TTBindingPropertyItem.Destroy;
begin
  if Assigned(FConverter) then
    FConverter.Free;
  inherited Destroy;
end;

procedure TTBindingPropertyItem.AfterConstruction;
begin
  inherited AfterConstruction;
  FControlIsString := TTBindingRtti.IsString(
    FControlProperty.PropertyType.Handle);
  if FIsNullable then
  begin
    FNullableTypeInfo := FNullableType.Handle;
    FInnerField := FNullableType.GetField('FValue');
    FSetValueMethod := FNullableType.GetMethod('SetValue');
  end;
end;

function TTBindingPropertyItem.InnerValue(const ANullable: TTValue): TTValue;
begin
  result := FInnerField.GetValue(ANullable.GetReferenceToRawData);
end;

function TTBindingPropertyItem.WrapValue(const AInner: TTValue): TTValue;
begin
  TValue.Make(nil, FNullableTypeInfo, result);
  FSetValueMethod.Invoke(result, [AInner]);
end;

function TTBindingPropertyItem.NullValue: TTValue;
begin
  TValue.Make(nil, FNullableTypeInfo, result);
end;

procedure TTBindingPropertyItem.ClearControl;
begin
  if FControlIsString then
    FControlProperty.SetValue(FControl, TValue.From<String>(String.Empty));
end;

procedure TTBindingPropertyItem.ApplyValue(const AValue: TTValue);
var
  LValue: TTValue;
begin
  LValue := AValue;
  if Assigned(FConverter) then
    LValue := FConverter.EntityToControlValue(LValue);
  FControlProperty.SetValue(FControl, LValue);
end;

procedure TTBindingPropertyItem.ApplyNullable(const AValue: TTValue);
begin
  if AValue.IsNull then
    ClearControl
  else
    ApplyValue(InnerValue(AValue));
end;

procedure TTBindingPropertyItem.Apply(const AEntity: TObject);
var
  LValue: TTValue;
begin
  LValue := EntityProperty.GetValue(AEntity);
  if FIsNullable then
    ApplyNullable(LValue)
  else
    ApplyValue(LValue);
end;

procedure TTBindingPropertyItem.RetrieveValue(const AEntity: TObject);
var
  LValue: TTValue;
begin
  LValue := FControlProperty.GetValue(FControl);
  if Assigned(FConverter) then
    LValue := FConverter.ControlToEntityValue(LValue);
  EntityProperty.SetValue(AEntity, LValue);
end;

procedure TTBindingPropertyItem.RetrieveNullable(const AEntity: TObject);
var
  LControl: TTValue;
  LInner: TTValue;
begin
  LControl := FControlProperty.GetValue(FControl);
  if FControlIsString and LControl.AsString.Trim.IsEmpty then
    EntityProperty.SetValue(AEntity, NullValue)
  else
  begin
    LInner := LControl;
    if Assigned(FConverter) then
      LInner := FConverter.ControlToEntityValue(LControl);
    EntityProperty.SetValue(AEntity, WrapValue(LInner));
  end;
end;

procedure TTBindingPropertyItem.Retrieve(const AEntity: TObject);
begin
  if FIsNullable then
    RetrieveNullable(AEntity)
  else
    RetrieveValue(AEntity);
end;

{ TTBindingLookupItem }

constructor TTBindingLookupItem.Create(
  const AEntityPropertyName: String;
  const AEntityProperty: TRttiProperty;
  const AControl: TObject;
  const ASourceList: TObject;
  const ADisplayPropertyName: String;
  const AKeyPropertyName: String);
begin
  inherited Create(AEntityPropertyName, AEntityProperty);
  FContext := TRttiContext.Create;
  FControl := AControl;
  FItemsProperty := FindProperty(AControl, 'Items');
  FItemIndexProperty := FindProperty(AControl, 'ItemIndex');
  FSourceList := ASourceList;
  FDisplayPropertyName := ADisplayPropertyName;
  FKeyPropertyName := AKeyPropertyName;
  FKeys := TList<TTValue>.Create;
  FIsObject := AEntityProperty.PropertyType.TypeKind = tkClass;
end;

destructor TTBindingLookupItem.Destroy;
begin
  FKeys.Free;
  FContext.Free;
  inherited Destroy;
end;

function TTBindingLookupItem.FindProperty(
  const AObject: TObject;
  const APropertyName: String): TRttiProperty;
begin
  result := FContext.GetType(AObject.ClassType).GetProperty(APropertyName);
  if not Assigned(result) then
    raise ETBindingPropertyNotFound.Create(
      AObject.ClassName, APropertyName);
end;

function TTBindingLookupItem.GetItems: TStrings;
begin
  result := FItemsProperty.GetValue(FControl).AsObject as TStrings;
end;

procedure TTBindingLookupItem.EnumerateSourceList;
var
  LDisplayProp: TRttiProperty;
  LKeyProp: TRttiProperty;
  LRttiType: TRttiType;
  LGetEnumerator: TRttiMethod;
  LEnumerator: TObject;
  LEnumeratorType: TRttiType;
  LMoveNext: TRttiMethod;
  LCurrentProp: TRttiProperty;
  LCurrent: TTValue;
  LItem: TObject;
begin
  LDisplayProp := nil;
  LKeyProp := nil;

  LRttiType := FContext.GetType(FSourceList.ClassType);
  LGetEnumerator := LRttiType.GetMethod('GetEnumerator');
  LEnumerator := LGetEnumerator.Invoke(FSourceList, []).AsObject;
  try
    LEnumeratorType := FContext.GetType(LEnumerator.ClassType);
    LMoveNext := LEnumeratorType.GetMethod('MoveNext');
    LCurrentProp := LEnumeratorType.GetProperty('Current');

    while LMoveNext.Invoke(LEnumerator, []).AsBoolean do
    begin
      LCurrent := LCurrentProp.GetValue(LEnumerator);
      LItem := LCurrent.AsObject;

      if not Assigned(LDisplayProp) then
      begin
        LDisplayProp := FindProperty(LItem, FDisplayPropertyName);
        if not FIsObject then
          LKeyProp := FindProperty(LItem, FKeyPropertyName);
      end;

      if FIsObject then
      begin
        GetItems.AddObject(LDisplayProp.GetValue(LItem).AsString, LItem);
        FKeys.Add(LCurrent);
      end
      else
      begin
        GetItems.Add(LDisplayProp.GetValue(LItem).AsString);
        FKeys.Add(LKeyProp.GetValue(LItem));
      end;
    end;
  finally
    LEnumerator.Free;
  end;
end;

procedure TTBindingLookupItem.Populate;
begin
  GetItems.Clear;
  FKeys.Clear;
  if Assigned(FSourceList) then
    EnumerateSourceList;
end;

function TTBindingLookupItem.IsMatch(
  const AKey: TTValue; const AEntityValue: TTValue): Boolean;
begin
  if FIsObject then
    result := AKey.AsObject = AEntityValue.AsObject
  else
    result := AKey.AsVariant = AEntityValue.AsVariant;
end;

procedure TTBindingLookupItem.Apply(const AEntity: TObject);
var
  LEntityValue: TTValue;
  LResult: Integer;
  LIndex: Integer;
begin
  LEntityValue := EntityProperty.GetValue(AEntity);
  LResult := -1;
  for LIndex := 0 to FKeys.Count - 1 do
    if IsMatch(FKeys[LIndex], LEntityValue) then
    begin
      LResult := LIndex;
      Break;
    end;
  FItemIndexProperty.SetValue(FControl, TValue.From<Integer>(LResult));
end;

procedure TTBindingLookupItem.Retrieve(const AEntity: TObject);
var
  LIndex: Integer;
begin
  LIndex := FItemIndexProperty.GetValue(FControl).AsInteger;
  if (LIndex >= 0) and (LIndex < FKeys.Count) then
    EntityProperty.SetValue(AEntity, FKeys[LIndex]);
end;

procedure TTBindingLookupItem.UpdateSourceList(const ASourceList: TObject);
begin
  FSourceList := ASourceList;
end;

{ TTBinding }

constructor TTBinding.Create(const AEntity: TObject);
begin
  Create(AEntity, nil);
end;

constructor TTBinding.Create(
  const AEntity: TObject;
  const AContainer: TObject);
begin
  inherited Create;
  FContext := TRttiContext.Create;
  FEntity := AEntity;
  FContainer := AContainer;
  FItems := TTObjectList<TTBindingItem>.Create;
end;

destructor TTBinding.Destroy;
begin
  FItems.Free;
  FContext.Free;
  inherited Destroy;
end;

procedure TTBinding.AfterConstruction;
begin
  inherited AfterConstruction;
  if Assigned(FContainer) then
    ScanContainer;
end;

function TTBinding.FindProperty(
  const AObject: TObject;
  const APropertyName: String): TRttiProperty;
begin
  result := FContext.GetType(AObject.ClassType).GetProperty(APropertyName);
  if not Assigned(result) then
    raise ETBindingPropertyNotFound.Create(
      AObject.ClassName, APropertyName);
end;

function TTBinding.FindLookupItem(
  const AEntityProperty: String): TTBindingLookupItem;
var
  LItem: TTBindingItem;
begin
  result := nil;
  for LItem in FItems do
    if (LItem is TTBindingLookupItem) and
      (LItem.EntityPropertyName = AEntityProperty) then
    begin
      result := TTBindingLookupItem(LItem);
      Break;
    end;

  if not Assigned(result) then
    raise ETBindingLookupNotFound.Create(AEntityProperty);
end;

function TTBinding.FieldObject(const AField: TRttiField): TObject;
var
  LValue: TTValue;
begin
  result := nil;
  if Assigned(AField.FieldType) and
    (AField.FieldType.TypeKind = tkClass) then
  begin
    LValue := AField.GetValue(FContainer);
    if LValue.IsObject then
      result := LValue.AsObject;
  end;
end;

procedure TTBinding.ScanContainer;
var
  LType: TRttiType;
  LField: TRttiField;
begin
  LType := FContext.GetType(FContainer.ClassType);
  for LField in LType.GetFields do
    ScanField(LField);
end;

procedure TTBinding.ScanField(const AField: TRttiField);
var
  LControl: TObject;
  LBind: TBindAttribute;
  LLookup: TBindLookupAttribute;
begin
  LControl := FieldObject(AField);
  if Assigned(LControl) then
  begin
    LBind := AField.GetAttribute<TBindAttribute>;
    if Assigned(LBind) then
      Bind(LBind.EntityProperty, LControl, LBind.ControlProperty)
    else
    begin
      LLookup := AField.GetAttribute<TBindLookupAttribute>;
      if Assigned(LLookup) then
        AddLookup(
          LLookup.EntityProperty,
          LControl,
          nil,
          LLookup.DisplayProperty,
          LLookup.KeyProperty);
    end;
  end;
end;

procedure TTBinding.Bind(
  const AEntityProperty: String;
  const AControl: TObject;
  const AControlProperty: String);
var
  LEntityProp: TRttiProperty;
  LControlProp: TRttiProperty;
  LNullableType: TRttiType;
  LResolveType: PTypeInfo;
  LControlType: PTypeInfo;
  LConverter: TTBindingConverter;
  LConverterClass: TTBindingConverterClass;
begin
  LEntityProp := FindProperty(FEntity, AEntityProperty);
  LControlProp := FindProperty(AControl, AControlProperty);

  LNullableType := nil;
  if TTBindingRtti.IsNullable(LEntityProp.PropertyType.Handle) then
  begin
    LNullableType := LEntityProp.PropertyType;
    LResolveType := TTBindingRtti.InnerType(LNullableType).Handle;
  end
  else
    LResolveType := LEntityProp.PropertyType.Handle;

  LControlType := LControlProp.PropertyType.Handle;

  LConverter := nil;
  if LResolveType <> LControlType then
    if (not TTBindingRtti.IsString(LResolveType)) or
      (not TTBindingRtti.IsString(LControlType)) then
    begin
      LConverterClass := TTBindingConverterRegistry.Instance.FindConverter(
        LResolveType, LControlType);
      if not Assigned(LConverterClass) then
        raise ETBindingConverterRequired.Create(
          AEntityProperty,
          AControlProperty,
          LResolveType,
          LControlType);
      LConverter := LConverterClass.Create;
    end;

  FItems.Add(TTBindingPropertyItem.Create(
    AEntityProperty,
    LEntityProp,
    AControl,
    LControlProp,
    LConverter,
    LNullableType));
end;

procedure TTBinding.Bind(
  const AEntityProperty: String;
  const AControl: TObject;
  const AControlProperty: String;
  const AConverterClass: TTBindingConverterClass);
var
  LEntityProp: TRttiProperty;
  LControlProp: TRttiProperty;
  LNullableType: TRttiType;
begin
  LEntityProp := FindProperty(FEntity, AEntityProperty);
  LControlProp := FindProperty(AControl, AControlProperty);

  LNullableType := nil;
  if TTBindingRtti.IsNullable(LEntityProp.PropertyType.Handle) then
    LNullableType := LEntityProp.PropertyType;

  FItems.Add(TTBindingPropertyItem.Create(
    AEntityProperty,
    LEntityProp,
    AControl,
    LControlProp,
    AConverterClass.Create,
    LNullableType));
end;

procedure TTBinding.AddLookup(
  const AEntityProperty: String;
  const AControl: TObject;
  const ASourceList: TObject;
  const ADisplayProperty: String;
  const AKeyProperty: String);
var
  LEntityProp: TRttiProperty;
begin
  LEntityProp := FindProperty(FEntity, AEntityProperty);

  FItems.Add(TTBindingLookupItem.Create(
    AEntityProperty,
    LEntityProp,
    AControl,
    ASourceList,
    ADisplayProperty,
    AKeyProperty));
end;

procedure TTBinding.BindLookup(
  const AEntityProperty: String;
  const AControl: TObject;
  const ASourceList: TObject;
  const ADisplayProperty: String;
  const AKeyProperty: String);
begin
  AddLookup(
    AEntityProperty,
    AControl,
    ASourceList,
    ADisplayProperty,
    AKeyProperty);
end;

procedure TTBinding.SetLookupSource(
  const AEntityProperty: String;
  const ASourceList: TObject);
var
  LItem: TTBindingLookupItem;
begin
  LItem := FindLookupItem(AEntityProperty);
  LItem.UpdateSourceList(ASourceList);
end;

procedure TTBinding.Populate;
var
  LItem: TTBindingItem;
begin
  for LItem in FItems do
    LItem.Populate;
end;

procedure TTBinding.Apply;
var
  LItem: TTBindingItem;
begin
  for LItem in FItems do
    LItem.Apply(FEntity);
end;

procedure TTBinding.Retrieve;
var
  LItem: TTBindingItem;
begin
  for LItem in FItems do
    LItem.Retrieve(FEntity);
end;

procedure TTBinding.Repopulate(
  const AEntityProperty: String;
  const ASourceList: TObject);
var
  LItem: TTBindingLookupItem;
begin
  LItem := FindLookupItem(AEntityProperty);
  LItem.UpdateSourceList(ASourceList);
  LItem.Populate;
end;

end.
