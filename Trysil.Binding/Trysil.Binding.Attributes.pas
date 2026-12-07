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

end.
