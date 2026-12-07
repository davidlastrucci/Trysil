(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Converter;

interface

uses
  System.SysUtils,
  System.Rtti,
  System.TypInfo,
  System.Generics.Collections;

type

{ TTBindingRtti }

  TTBindingRtti = class
  public
    class function IsString(const ATypeInfo: PTypeInfo): Boolean;
    class function IsNullable(const ATypeInfo: PTypeInfo): Boolean;
    class function InnerType(const AType: TRttiType): TRttiType;
  end;

{ TTBindingConverter }

  TTBindingConverter = class abstract
  public
    function EntityToControlValue(const AValue: TValue): TValue;
      virtual; abstract;
    function ControlToEntityValue(const AValue: TValue): TValue;
      virtual; abstract;
  end;

{ TTBindingConverterClass }

  TTBindingConverterClass = class of TTBindingConverter;

{ TTBindingConverterRegistry }

  TTBindingConverterRegistry = class sealed
  strict private
    class var FInstance: TTBindingConverterRegistry;

    class constructor ClassCreate;
    class destructor ClassDestroy;
  strict private
    FConverters: TDictionary<String, TTBindingConverterClass>;

    function GetKey(
      const ASourceType: PTypeInfo;
      const ATargetType: PTypeInfo): String;
  public
    constructor Create;
    destructor Destroy; override;

    procedure RegisterConverter<S, T>(
      const AConverterClass: TTBindingConverterClass);

    function FindConverter(
      const ASourceType: PTypeInfo;
      const ATargetType: PTypeInfo): TTBindingConverterClass;

    class property Instance: TTBindingConverterRegistry read FInstance;
  end;

{ TTIntegerBindingConverter }

  TTIntegerBindingConverter = class(TTBindingConverter)
  public
    function EntityToControlValue(const AValue: TValue): TValue; override;
    function ControlToEntityValue(const AValue: TValue): TValue; override;
  end;

{ TTInt64BindingConverter }

  TTInt64BindingConverter = class(TTBindingConverter)
  public
    function EntityToControlValue(const AValue: TValue): TValue; override;
    function ControlToEntityValue(const AValue: TValue): TValue; override;
  end;

{ TTDoubleBindingConverter }

  TTDoubleBindingConverter = class(TTBindingConverter)
  public
    function EntityToControlValue(const AValue: TValue): TValue; override;
    function ControlToEntityValue(const AValue: TValue): TValue; override;
  end;

{ TTDateTimeBindingConverter }

  TTDateTimeBindingConverter = class(TTBindingConverter)
  public
    function EntityToControlValue(const AValue: TValue): TValue; override;
    function ControlToEntityValue(const AValue: TValue): TValue; override;
  end;

{ TTBooleanBindingConverter }

  TTBooleanBindingConverter = class(TTBindingConverter)
  public
    function EntityToControlValue(const AValue: TValue): TValue; override;
    function ControlToEntityValue(const AValue: TValue): TValue; override;
  end;

implementation

{ TTBindingRtti }

class function TTBindingRtti.IsString(const ATypeInfo: PTypeInfo): Boolean;
begin
  result := ATypeInfo.Kind in [tkString, tkLString, tkWString, tkUString];
end;

class function TTBindingRtti.IsNullable(const ATypeInfo: PTypeInfo): Boolean;
begin
  result := String(ATypeInfo.Name).StartsWith('TTNullable<');
end;

class function TTBindingRtti.InnerType(const AType: TRttiType): TRttiType;
var
  LField: TRttiField;
begin
  result := nil;
  LField := AType.GetField('FValue');
  if Assigned(LField) then
    result := LField.FieldType;
end;

{ TTBindingConverterRegistry }

class constructor TTBindingConverterRegistry.ClassCreate;
begin
  FInstance := TTBindingConverterRegistry.Create;
end;

class destructor TTBindingConverterRegistry.ClassDestroy;
begin
  FInstance.Free;
end;

constructor TTBindingConverterRegistry.Create;
begin
  inherited Create;
  FConverters := TDictionary<String, TTBindingConverterClass>.Create;
end;

destructor TTBindingConverterRegistry.Destroy;
begin
  FConverters.Free;
  inherited Destroy;
end;

function TTBindingConverterRegistry.GetKey(
  const ASourceType: PTypeInfo;
  const ATargetType: PTypeInfo): String;
begin
  result := Format('%s:%s', [ASourceType.Name, ATargetType.Name]);
end;

procedure TTBindingConverterRegistry.RegisterConverter<S, T>(
  const AConverterClass: TTBindingConverterClass);
begin
  FConverters.AddOrSetValue(
    GetKey(TypeInfo(S), TypeInfo(T)), AConverterClass);
end;

function TTBindingConverterRegistry.FindConverter(
  const ASourceType: PTypeInfo;
  const ATargetType: PTypeInfo): TTBindingConverterClass;
begin
  if not FConverters.TryGetValue(
    GetKey(ASourceType, ATargetType), result) then
    if not (TTBindingRtti.IsString(ATargetType) and
      FConverters.TryGetValue(
        GetKey(ASourceType, TypeInfo(String)), result)) then
      if not (TTBindingRtti.IsString(ASourceType) and
        FConverters.TryGetValue(
          GetKey(TypeInfo(String), ATargetType), result)) then
        result := nil;
end;

{ TTIntegerBindingConverter }

function TTIntegerBindingConverter.EntityToControlValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<String>(AValue.AsInteger.ToString);
end;

function TTIntegerBindingConverter.ControlToEntityValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<Integer>(AValue.AsString.ToInteger);
end;

{ TTInt64BindingConverter }

function TTInt64BindingConverter.EntityToControlValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<String>(AValue.AsInt64.ToString);
end;

function TTInt64BindingConverter.ControlToEntityValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<Int64>(AValue.AsString.ToInt64);
end;

{ TTDoubleBindingConverter }

function TTDoubleBindingConverter.EntityToControlValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<String>(FloatToStr(AValue.AsExtended));
end;

function TTDoubleBindingConverter.ControlToEntityValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<Double>(StrToFloat(AValue.AsString));
end;

{ TTDateTimeBindingConverter }

function TTDateTimeBindingConverter.EntityToControlValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<String>(DateTimeToStr(AValue.AsType<TDateTime>));
end;

function TTDateTimeBindingConverter.ControlToEntityValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<TDateTime>(StrToDateTime(AValue.AsString));
end;

{ TTBooleanBindingConverter }

function TTBooleanBindingConverter.EntityToControlValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<String>(BoolToStr(AValue.AsBoolean, True));
end;

function TTBooleanBindingConverter.ControlToEntityValue(
  const AValue: TValue): TValue;
begin
  result := TValue.From<Boolean>(StrToBool(AValue.AsString));
end;

initialization
  TTBindingConverterRegistry.Instance.RegisterConverter<Integer, String>(
    TTIntegerBindingConverter);
  TTBindingConverterRegistry.Instance.RegisterConverter<Int64, String>(
    TTInt64BindingConverter);
  TTBindingConverterRegistry.Instance.RegisterConverter<Double, String>(
    TTDoubleBindingConverter);
  TTBindingConverterRegistry.Instance.RegisterConverter<TDateTime, String>(
    TTDateTimeBindingConverter);
  TTBindingConverterRegistry.Instance.RegisterConverter<Boolean, String>(
    TTBooleanBindingConverter);

end.
