(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.List;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Rtti,
  System.TypInfo,
  System.Math,
  System.Generics.Collections,
  System.Generics.Defaults,

  Trysil.Rtti,
  Trysil.Generics.Collections,
  Trysil.Binding.Attributes,
  Trysil.Binding.Converter,
  Trysil.Binding.Exceptions;

type

{ TTListBindingColumn }

  TTListBindingColumn = class
  strict private
    FContext: TRttiContext;
    FPath: TArray<String>;
    FFormat: String;
    FItemName: String;

    function ReadMember(const AObject: TObject; const AName: String): TValue;
    function NextObject(const AValue: TValue): TObject;
    function IsLazy(const AObject: TObject): Boolean;
    function Unwrap(const AValue: TValue): TValue;
    function IsDateTime(const AValue: TValue): Boolean;
    function FormatValue(const AValue: TValue): String;
    function ConvertValue(const AValue: TValue): String;
  public
    constructor Create(
      const APropertyPath: String; const AFormat: String); overload;
    constructor Create(
      const APropertyPath: String;
      const AFormat: String;
      const AItemName: String); overload;

    function GetValue(const AEntity: TObject): TValue;
    function GetText(const AEntity: TObject): String;

    property ItemName: String read FItemName;
  end;

{ TTListBindingComparer }

  TTListBindingComparer = class
  strict private
    function CompareKinds(const ALeft: TValue; const ARight: TValue): Integer;
  public
    function Compare(const ALeft: TValue; const ARight: TValue): Integer;
  end;

{ TTListBinding<T> }

  TTListBinding<T: class> = class abstract
  strict private
    FContainer: TObject;
    FControl: TComponent;
    FColumns: TObjectList<TTListBindingColumn>;
    FEntities: TList<T>;
    FComparer: TTListBindingComparer;
    FSortColumn: Integer;
    FSortDescending: Boolean;
    FSortOnColumnClick: Boolean;

    function FindControlField: TRttiField;
    procedure AddAttributeColumn(const AAttribute: TCustomAttribute);
    procedure ReadColumns;
    function CompareEntities(const ALeft: T; const ARight: T): Integer;
    procedure SortEntities;
    function RowTexts(const AEntity: T): TArray<String>;
    function ContainsEntity(const AEntity: T): Boolean;
    procedure ShowRows;
    function GetSelected: T;
  strict protected
    function GetColumnCount: Integer; virtual; abstract;
    procedure BeginUpdate; virtual; abstract;
    procedure EndUpdate; virtual; abstract;
    procedure ClearRows; virtual; abstract;
    procedure AddRow(
      const AEntity: T; const ATexts: TArray<String>); virtual; abstract;
    function GetSelectedEntity: T; virtual; abstract;
    procedure SelectEntity(const AEntity: T); virtual; abstract;
    procedure ShowSortIndicator(
      const AColumn: Integer;
      const ADescending: Boolean); virtual; abstract;

    procedure CheckColumns; virtual;
    procedure ColumnClicked(const AColumn: Integer);

    property Columns: TObjectList<TTListBindingColumn> read FColumns;
  public
    constructor Create(
      const AContainer: TObject; const AControl: TComponent); overload;
    constructor Create(const AControl: TComponent); overload;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    procedure AddColumn(const APropertyPath: String); overload;
    procedure AddColumn(
      const APropertyPath: String; const AFormat: String); overload;
    procedure Apply(const AEntities: TEnumerable<T>);
    procedure Sort(const AColumn: Integer; const ADescending: Boolean);
    procedure Select(const AEntity: T); overload;
    procedure Select(const APredicate: TTPredicate<T>); overload;

    property Selected: T read GetSelected;
    property SortColumn: Integer read FSortColumn;
    property SortDescending: Boolean read FSortDescending;
    property SortOnColumnClick: Boolean
      read FSortOnColumnClick write FSortOnColumnClick;
  end;

implementation

{ TTListBindingColumn }

constructor TTListBindingColumn.Create(
  const APropertyPath: String; const AFormat: String);
begin
  Create(APropertyPath, AFormat, String.Empty);
end;

constructor TTListBindingColumn.Create(
  const APropertyPath: String;
  const AFormat: String;
  const AItemName: String);
begin
  inherited Create;
  FContext := TRttiContext.Create;
  FPath := APropertyPath.Split(['.']);
  FFormat := AFormat;
  FItemName := AItemName;
end;

function TTListBindingColumn.ReadMember(
  const AObject: TObject; const AName: String): TValue;
var
  LProperty: TRttiProperty;
begin
  LProperty := FContext.GetType(AObject.ClassType).GetProperty(AName);
  if not Assigned(LProperty) then
    raise ETBindingPropertyNotFound.Create(AObject.ClassName, AName);
  result := LProperty.GetValue(AObject);
end;

function TTListBindingColumn.IsLazy(const AObject: TObject): Boolean;
begin
  result := AObject.ClassName.StartsWith('TTLazy<');
end;

function TTListBindingColumn.NextObject(const AValue: TValue): TObject;
begin
  result := nil;
  if AValue.IsObject then
  begin
    result := AValue.AsObject;
    if Assigned(result) and IsLazy(result) then
      result := ReadMember(result, 'Entity').AsObject;
  end;
end;

function TTListBindingColumn.Unwrap(const AValue: TValue): TValue;
begin
  result := AValue;
  if AValue.IsNullable then
  begin
    if AValue.IsNull then
      result := TValue.Empty
    else
      result := AValue.NullableValue;
  end
  else if AValue.IsObject then
    result := TValue.Empty;
end;

function TTListBindingColumn.GetValue(const AEntity: TObject): TValue;
var
  LObject: TObject;
  LIndex: Integer;
begin
  result := TValue.Empty;
  LObject := AEntity;
  LIndex := 0;
  while Assigned(LObject) and (LIndex < Length(FPath)) do
  begin
    if LIndex < High(FPath) then
      LObject := NextObject(ReadMember(LObject, FPath[LIndex]))
    else
      result := Unwrap(ReadMember(LObject, FPath[LIndex]));
    Inc(LIndex);
  end;
end;

function TTListBindingColumn.IsDateTime(const AValue: TValue): Boolean;
begin
  result := (AValue.TypeInfo = TypeInfo(TDateTime)) or
    (AValue.TypeInfo = TypeInfo(TDate)) or
    (AValue.TypeInfo = TypeInfo(TTime));
end;

function TTListBindingColumn.FormatValue(const AValue: TValue): String;
begin
  if IsDateTime(AValue) then
    result := FormatDateTime(FFormat, AValue.AsExtended)
  else if AValue.Kind in [tkInteger, tkInt64] then
    result := FormatFloat(FFormat, AValue.AsInt64)
  else if AValue.Kind = tkFloat then
    result := FormatFloat(FFormat, AValue.AsExtended)
  else
    result := ConvertValue(AValue);
end;

function TTListBindingColumn.ConvertValue(const AValue: TValue): String;
var
  LConverterClass: TTBindingConverterClass;
  LConverter: TTBindingConverter;
begin
  LConverterClass := TTBindingConverterRegistry.Instance.FindConverter(
    AValue.TypeInfo, TypeInfo(String));
  if Assigned(LConverterClass) then
  begin
    LConverter := LConverterClass.Create;
    try
      result := LConverter.EntityToControlValue(AValue).AsString;
    finally
      LConverter.Free;
    end;
  end
  else
    result := AValue.ToString;
end;

function TTListBindingColumn.GetText(const AEntity: TObject): String;
var
  LValue: TValue;
begin
  LValue := GetValue(AEntity);
  if LValue.IsEmpty then
    result := String.Empty
  else if FFormat.IsEmpty then
    result := ConvertValue(LValue)
  else
    result := FormatValue(LValue);
end;

{ TTListBindingComparer }

function TTListBindingComparer.CompareKinds(
  const ALeft: TValue; const ARight: TValue): Integer;
begin
  if ALeft.Kind in [tkInteger, tkInt64, tkEnumeration] then
    result := CompareValue(ALeft.AsOrdinal, ARight.AsOrdinal)
  else if ALeft.Kind = tkFloat then
    result := CompareValue(ALeft.AsExtended, ARight.AsExtended)
  else
    result := CompareText(ALeft.ToString, ARight.ToString);
end;

function TTListBindingComparer.Compare(
  const ALeft: TValue; const ARight: TValue): Integer;
begin
  if ALeft.IsEmpty and ARight.IsEmpty then
    result := 0
  else if ALeft.IsEmpty then
    result := 1
  else if ARight.IsEmpty then
    result := -1
  else
    result := CompareKinds(ALeft, ARight);
end;

{ TTListBinding<T> }

constructor TTListBinding<T>.Create(
  const AContainer: TObject; const AControl: TComponent);
begin
  inherited Create;
  FContainer := AContainer;
  FControl := AControl;
  FColumns := TObjectList<TTListBindingColumn>.Create(True);
  FEntities := TList<T>.Create;
  FComparer := TTListBindingComparer.Create;
  FSortColumn := -1;
  FSortDescending := False;
  FSortOnColumnClick := True;
end;

constructor TTListBinding<T>.Create(const AControl: TComponent);
begin
  Create(nil, AControl);
end;

destructor TTListBinding<T>.Destroy;
begin
  FComparer.Free;
  FEntities.Free;
  FColumns.Free;
  inherited Destroy;
end;

procedure TTListBinding<T>.AfterConstruction;
begin
  inherited AfterConstruction;
  if Assigned(FContainer) then
  begin
    ReadColumns;
    CheckColumns;
  end;
end;

function TTListBinding<T>.FindControlField: TRttiField;
var
  LContext: TRttiContext;
  LField: TRttiField;
begin
  result := nil;
  LContext := TRttiContext.Create;
  for LField in LContext.GetType(FContainer.ClassType).GetFields do
    if (not Assigned(result)) and Assigned(LField.FieldType) and
      (LField.FieldType.TypeKind = tkClass) and
      (LField.GetValue(FContainer).AsObject = FControl) then
      result := LField;
end;

procedure TTListBinding<T>.AddAttributeColumn(
  const AAttribute: TCustomAttribute);
var
  LColumn: TBindColumnAttribute;
  LItem: TBindItemAttribute;
begin
  if AAttribute is TBindColumnAttribute then
  begin
    LColumn := TBindColumnAttribute(AAttribute);
    FColumns.Add(
      TTListBindingColumn.Create(LColumn.PropertyPath, LColumn.Format));
  end
  else if AAttribute is TBindItemAttribute then
  begin
    LItem := TBindItemAttribute(AAttribute);
    FColumns.Add(TTListBindingColumn.Create(
      LItem.PropertyPath, LItem.Format, LItem.ItemName));
  end;
end;

procedure TTListBinding<T>.ReadColumns;
var
  LField: TRttiField;
  LAttribute: TCustomAttribute;
begin
  LField := FindControlField;
  if Assigned(LField) then
    for LAttribute in LField.GetAttributes do
      AddAttributeColumn(LAttribute);
end;

procedure TTListBinding<T>.CheckColumns;
begin
  if FColumns.Count = 0 then
    raise ETBindingColumnsNotFound.Create(FControl.Name);
  if GetColumnCount <> FColumns.Count then
    raise ETBindingColumnCount.Create(
      FControl.Name, GetColumnCount, FColumns.Count);
end;

function TTListBinding<T>.CompareEntities(
  const ALeft: T; const ARight: T): Integer;
var
  LColumn: TTListBindingColumn;
  LLeft: TValue;
  LRight: TValue;
begin
  LColumn := FColumns[FSortColumn];
  LLeft := LColumn.GetValue(ALeft);
  LRight := LColumn.GetValue(ARight);
  result := FComparer.Compare(LLeft, LRight);
  if FSortDescending and not (LLeft.IsEmpty or LRight.IsEmpty) then
    result := -result;
end;

procedure TTListBinding<T>.SortEntities;
begin
  if (FSortColumn >= 0) and (FSortColumn < FColumns.Count) then
    FEntities.Sort(TComparer<T>.Construct(CompareEntities));
end;

function TTListBinding<T>.RowTexts(const AEntity: T): TArray<String>;
var
  LColumn: TTListBindingColumn;
begin
  result := [];
  for LColumn in FColumns do
    result := result + [LColumn.GetText(AEntity)];
end;

function TTListBinding<T>.ContainsEntity(const AEntity: T): Boolean;
var
  LEntity: T;
begin
  result := False;
  for LEntity in FEntities do
    if LEntity = AEntity then
      result := True;
end;

procedure TTListBinding<T>.ShowRows;
var
  LSelected: T;
  LEntity: T;
begin
  LSelected := GetSelectedEntity;
  BeginUpdate;
  try
    ClearRows;
    for LEntity in FEntities do
      AddRow(LEntity, RowTexts(LEntity));
  finally
    EndUpdate;
  end;
  ShowSortIndicator(FSortColumn, FSortDescending);
  if Assigned(LSelected) and ContainsEntity(LSelected) then
    SelectEntity(LSelected);
end;

procedure TTListBinding<T>.AddColumn(const APropertyPath: String);
begin
  AddColumn(APropertyPath, String.Empty);
end;

procedure TTListBinding<T>.AddColumn(
  const APropertyPath: String; const AFormat: String);
begin
  FColumns.Add(TTListBindingColumn.Create(APropertyPath, AFormat));
end;

procedure TTListBinding<T>.Apply(const AEntities: TEnumerable<T>);
begin
  CheckColumns;
  FEntities.Clear;
  FEntities.AddRange(AEntities);
  SortEntities;
  ShowRows;
end;

procedure TTListBinding<T>.Sort(
  const AColumn: Integer; const ADescending: Boolean);
begin
  FSortColumn := AColumn;
  FSortDescending := ADescending;
  SortEntities;
  ShowRows;
end;

procedure TTListBinding<T>.ColumnClicked(const AColumn: Integer);
begin
  if FSortOnColumnClick then
    Sort(AColumn, (AColumn = FSortColumn) and not FSortDescending);
end;

procedure TTListBinding<T>.Select(const AEntity: T);
begin
  SelectEntity(AEntity);
end;

procedure TTListBinding<T>.Select(const APredicate: TTPredicate<T>);
var
  LFound: T;
  LEntity: T;
begin
  LFound := nil;
  for LEntity in FEntities do
    if (not Assigned(LFound)) and APredicate(LEntity) then
      LFound := LEntity;
  SelectEntity(LFound);
end;

function TTListBinding<T>.GetSelected: T;
begin
  result := GetSelectedEntity;
end;

end.
