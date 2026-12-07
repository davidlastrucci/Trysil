(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Exceptions;

interface

uses
  System.SysUtils,
  System.TypInfo,
  Trysil.Consts,
  Trysil.Exceptions,

  Trysil.Binding.Consts;

type

{ ETBindingPropertyNotFound }

  ETBindingPropertyNotFound = class(ETException)
  public
    constructor Create(const AClassName: String; const APropertyName: String);
  end;

{ ETBindingConverterRequired }

  ETBindingConverterRequired = class(ETException)
  public
    constructor Create(
      const AEntityProperty: String;
      const AControlProperty: String;
      const AEntityType: PTypeInfo;
      const AControlType: PTypeInfo);
  end;

{ ETBindingLookupNotFound }

  ETBindingLookupNotFound = class(ETException)
  public
    constructor Create(const AEntityProperty: String);
  end;

implementation

{ ETBindingPropertyNotFound }

constructor ETBindingPropertyNotFound.Create(
  const AClassName: String; const APropertyName: String);
begin
  inherited CreateFmt(
    TTLanguage.Instance.Translate(SBindingPropertyNotFound), [
      APropertyName, AClassName]);
end;

{ ETBindingConverterRequired }

constructor ETBindingConverterRequired.Create(
  const AEntityProperty: String;
  const AControlProperty: String;
  const AEntityType: PTypeInfo;
  const AControlType: PTypeInfo);
begin
  inherited CreateFmt(
    TTLanguage.Instance.Translate(SBindingConverterRequired), [
      AEntityProperty, AEntityType.Name, AControlProperty, AControlType.Name]);
end;

{ ETBindingLookupNotFound }

constructor ETBindingLookupNotFound.Create(const AEntityProperty: String);
begin
  inherited CreateFmt(
    TTLanguage.Instance.Translate(SBindingLookupNotFound), [AEntityProperty]);
end;

end.
