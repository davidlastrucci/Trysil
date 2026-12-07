(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Binding.Consts;

interface

uses
  System.SysUtils,
  System.Classes;

resourcestring
  SBindingPropertyNotFound = 'Binding property "%s" not found on class "%s".';
  SBindingConverterRequired = 'No converter found for binding "%s" (%s) to "%s" (%s).';
  SBindingLookupNotFound = 'Binding lookup not found for property "%s".';
  SBindingColumnsNotFound = 'No binding columns declared for the control "%s".';
  SBindingColumnCount = 'The control "%s" has %d columns, but %d binding columns are declared.';
  SBindingItemNotFound = 'The item appearance of the control "%s" has no visible object named "%s".';

implementation

end.
