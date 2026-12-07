(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Attributes;

interface

uses
  System.SysUtils,
  System.Classes;

type

{ TBindAttribute }

  TBindAttribute = class(TCustomAttribute)
  strict private
    FEntityProperty: String;
    FControlProperty: String;
  public
    constructor Create(
      const AEntityProperty: String;
      const AControlProperty: String);

    property EntityProperty: String read FEntityProperty;
    property ControlProperty: String read FControlProperty;
  end;

{ TBindLookupAttribute }

  TBindLookupAttribute = class(TCustomAttribute)
  strict private
    FEntityProperty: String;
    FDisplayProperty: String;
    FKeyProperty: String;
  public
    constructor Create(
      const AEntityProperty: String;
      const ADisplayProperty: String;
      const AKeyProperty: String);

    property EntityProperty: String read FEntityProperty;
    property DisplayProperty: String read FDisplayProperty;
    property KeyProperty: String read FKeyProperty;
  end;

{ TBindColumnAttribute }

  TBindColumnAttribute = class(TCustomAttribute)
  strict private
    FPropertyPath: String;
    FFormat: String;
  public
    constructor Create(const APropertyPath: String); overload;
    constructor Create(
      const APropertyPath: String; const AFormat: String); overload;

    property PropertyPath: String read FPropertyPath;
    property Format: String read FFormat;
  end;

{ TBindItemAttribute }

  TBindItemAttribute = class(TCustomAttribute)
  strict private
    FPropertyPath: String;
    FItemName: String;
    FFormat: String;
  public
    constructor Create(
      const APropertyPath: String; const AItemName: String); overload;
    constructor Create(
      const APropertyPath: String;
      const AItemName: String;
      const AFormat: String); overload;

    property PropertyPath: String read FPropertyPath;
    property ItemName: String read FItemName;
    property Format: String read FFormat;
  end;

{ TDatasetFieldAttribute }

  TDatasetFieldAttribute = class(TCustomAttribute);

implementation

{ TBindAttribute }

constructor TBindAttribute.Create(
  const AEntityProperty: String;
  const AControlProperty: String);
begin
  inherited Create;
  FEntityProperty := AEntityProperty;
  FControlProperty := AControlProperty;
end;

{ TBindLookupAttribute }

constructor TBindLookupAttribute.Create(
  const AEntityProperty: String;
  const ADisplayProperty: String;
  const AKeyProperty: String);
begin
  inherited Create;
  FEntityProperty := AEntityProperty;
  FDisplayProperty := ADisplayProperty;
  FKeyProperty := AKeyProperty;
end;

{ TBindColumnAttribute }

constructor TBindColumnAttribute.Create(const APropertyPath: String);
begin
  Create(APropertyPath, String.Empty);
end;

constructor TBindColumnAttribute.Create(
  const APropertyPath: String; const AFormat: String);
begin
  inherited Create;
  FPropertyPath := APropertyPath;
  FFormat := AFormat;
end;

{ TBindItemAttribute }

constructor TBindItemAttribute.Create(
  const APropertyPath: String; const AItemName: String);
begin
  Create(APropertyPath, AItemName, String.Empty);
end;

constructor TBindItemAttribute.Create(
  const APropertyPath: String;
  const AItemName: String;
  const AFormat: String);
begin
  inherited Create;
  FPropertyPath := APropertyPath;
  FItemName := AItemName;
  FFormat := AFormat;
end;

end.
