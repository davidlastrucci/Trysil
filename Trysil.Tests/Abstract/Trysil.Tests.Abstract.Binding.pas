(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.Abstract.Binding;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  System.SysUtils,
  System.Classes,
  DUnitX.TestFramework,

  Trysil.Types,
  Trysil.Exceptions,
  Trysil.Context,
  Trysil.Generics.Collections,
  Trysil.Binding,
  Trysil.Binding.Attributes,
  Trysil.Binding.Exceptions,

  Trysil.Tests.Abstract.Base,
  Trysil.Tests.Model;

type

{ TTestBindEdit }

  TTestBindEdit = class
  strict private
    FText: String;
  public
    property Text: String read FText write FText;
  end;

{ TTestBindLabel }

  TTestBindLabel = class
  strict private
    FCaption: String;
  public
    property Caption: String read FCaption write FCaption;
  end;

{ TTestBindSpin }

  TTestBindSpin = class
  strict private
    FValue: Integer;
  public
    property Value: Integer read FValue write FValue;
  end;

{ TTestBindCombo }

  TTestBindCombo = class
  strict private
    FItems: TStrings;
    FItemIndex: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    property Items: TStrings read FItems;
    property ItemIndex: Integer read FItemIndex write FItemIndex;
  end;

{ TTestBindForm }

  TTestBindForm = class
  public
    [TBind('Name', 'Text')]
    FNameEdit: TTestBindEdit;

    [TBind('Email', 'Text')]
    FEmailEdit: TTestBindEdit;

    constructor Create;
    destructor Destroy; override;
  end;

{ TTestBindHolder }

  TTestBindHolder = class
  strict private
    FCountry: TTestCountry;
  public
    property Country: TTestCountry read FCountry write FCountry;
  end;

{ TTAbstractBindingTests }

  TTAbstractBindingTests = class(TTAbstractBaseTests)
  public
    [Test]
    procedure ApplyCopiesStringToControl;

    [Test]
    procedure RetrieveCopiesControlToString;

    [Test]
    procedure ApplyConvertsIntegerToControlText;

    [Test]
    procedure RetrieveConvertsControlTextToInteger;

    [Test]
    procedure ApplyConvertsDoubleToControlText;

    [Test]
    procedure RetrieveConvertsControlTextToDouble;

    [Test]
    procedure ApplyNullableWithValueSetsControl;

    [Test]
    procedure ApplyNullableNullClearsControl;

    [Test]
    procedure RetrieveEmptyStringSetsNullableNull;

    [Test]
    procedure RetrieveValueWrapsNullable;

    [Test]
    procedure AttributeScanBindsDeclaredFields;

    [Test]
    procedure MissingPropertyRaises;

    [Test]
    procedure MissingConverterRaises;

    [Test]
    procedure LookupApplySelectsMatchingItem;

    [Test]
    procedure LookupRetrieveSetsEntityKey;

    [Test]
    procedure RepopulateRefreshesLookupItems;

    [Test]
    procedure LookupObjectApplySelectsMatchingItem;

    [Test]
    procedure LookupObjectRetrieveSetsEntityReference;

    [Test]
    procedure IntegrationApplyRetrieveSaveRoundTrip;

    [Test]
    procedure IntegrationLookupDialogFlowRoundTrip;
  end;

implementation

{ TTestBindCombo }

constructor TTestBindCombo.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItemIndex := -1;
end;

destructor TTestBindCombo.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

{ TTestBindForm }

constructor TTestBindForm.Create;
begin
  inherited Create;
  FNameEdit := TTestBindEdit.Create;
  FEmailEdit := TTestBindEdit.Create;
end;

destructor TTestBindForm.Destroy;
begin
  FEmailEdit.Free;
  FNameEdit.Free;
  inherited Destroy;
end;

{ TTAbstractBindingTests }

procedure TTAbstractBindingTests.ApplyCopiesStringToControl;
var
  LCustomer: TTestCustomer;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LCustomer := TTestCustomer.Create;
  LEdit := TTestBindEdit.Create;
  try
    LCustomer.Name := 'Alice';
    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.Bind('Name', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual('Alice', LEdit.Text);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.RetrieveCopiesControlToString;
var
  LCustomer: TTestCustomer;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LCustomer := TTestCustomer.Create;
  LEdit := TTestBindEdit.Create;
  try
    LEdit.Text := 'Bob';
    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.Bind('Name', LEdit, 'Text');
      LBinding.Retrieve;
      Assert.AreEqual('Bob', LCustomer.Name);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.ApplyConvertsIntegerToControlText;
var
  LCustomer: TTestCustomerWithCountry;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LCustomer := TTestCustomerWithCountry.Create;
  LEdit := TTestBindEdit.Create;
  try
    LCustomer.CountryID := 42;
    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.Bind('CountryID', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual('42', LEdit.Text);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.RetrieveConvertsControlTextToInteger;
var
  LCustomer: TTestCustomerWithCountry;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LCustomer := TTestCustomerWithCountry.Create;
  LEdit := TTestBindEdit.Create;
  try
    LEdit.Text := '7';
    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.Bind('CountryID', LEdit, 'Text');
      LBinding.Retrieve;
      Assert.AreEqual<Integer>(7, LCustomer.CountryID);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.ApplyConvertsDoubleToControlText;
var
  LOrder: TTestOrder;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LOrder := TTestOrder.Create;
  LEdit := TTestBindEdit.Create;
  try
    LOrder.Amount := 12.5;
    LBinding := TTBinding.Create(LOrder);
    try
      LBinding.Bind('Amount', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual(FloatToStr(12.5), LEdit.Text);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LOrder.Free;
  end;
end;

procedure TTAbstractBindingTests.RetrieveConvertsControlTextToDouble;
var
  LOrder: TTestOrder;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LOrder := TTestOrder.Create;
  LEdit := TTestBindEdit.Create;
  try
    LEdit.Text := FloatToStr(3.25);
    LBinding := TTBinding.Create(LOrder);
    try
      LBinding.Bind('Amount', LEdit, 'Text');
      LBinding.Retrieve;
      Assert.AreEqual(3.25, LOrder.Amount, 0.0001);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LOrder.Free;
  end;
end;

procedure TTAbstractBindingTests.ApplyNullableWithValueSetsControl;
var
  LItem: TTestNullablePrimitives;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LItem := TTestNullablePrimitives.Create;
  LEdit := TTestBindEdit.Create;
  try
    LItem.Description := TTNullable<String>.Create('hello');
    LBinding := TTBinding.Create(LItem);
    try
      LBinding.Bind('Description', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual('hello', LEdit.Text);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LItem.Free;
  end;
end;

procedure TTAbstractBindingTests.ApplyNullableNullClearsControl;
var
  LItem: TTestNullablePrimitives;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LItem := TTestNullablePrimitives.Create;
  LEdit := TTestBindEdit.Create;
  try
    LEdit.Text := 'stale';
    LBinding := TTBinding.Create(LItem);
    try
      LBinding.Bind('Description', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual('', LEdit.Text);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LItem.Free;
  end;
end;

procedure TTAbstractBindingTests.RetrieveEmptyStringSetsNullableNull;
var
  LItem: TTestNullablePrimitives;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LItem := TTestNullablePrimitives.Create;
  LEdit := TTestBindEdit.Create;
  try
    LItem.Description := TTNullable<String>.Create('preset');
    LEdit.Text := '';
    LBinding := TTBinding.Create(LItem);
    try
      LBinding.Bind('Description', LEdit, 'Text');
      LBinding.Retrieve;
      Assert.IsTrue(LItem.Description.IsNull);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LItem.Free;
  end;
end;

procedure TTAbstractBindingTests.RetrieveValueWrapsNullable;
var
  LItem: TTestNullablePrimitives;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
begin
  LItem := TTestNullablePrimitives.Create;
  LEdit := TTestBindEdit.Create;
  try
    LEdit.Text := '9';
    LBinding := TTBinding.Create(LItem);
    try
      LBinding.Bind('Quantity', LEdit, 'Text');
      LBinding.Retrieve;
      Assert.IsFalse(LItem.Quantity.IsNull);
      Assert.AreEqual<Integer>(9, LItem.Quantity.Value);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LItem.Free;
  end;
end;

procedure TTAbstractBindingTests.AttributeScanBindsDeclaredFields;
var
  LCustomer: TTestCustomer;
  LForm: TTestBindForm;
  LBinding: TTBinding;
begin
  LCustomer := TTestCustomer.Create;
  LForm := TTestBindForm.Create;
  try
    LCustomer.Name := 'Carol';
    LCustomer.Email := 'carol@example.com';
    LBinding := TTBinding.Create(LCustomer, LForm);
    try
      LBinding.Apply;
      Assert.AreEqual('Carol', LForm.FNameEdit.Text);
      Assert.AreEqual('carol@example.com', LForm.FEmailEdit.Text);

      LForm.FNameEdit.Text := 'Caroline';
      LBinding.Retrieve;
      Assert.AreEqual('Caroline', LCustomer.Name);
    finally
      LBinding.Free;
    end;
  finally
    LForm.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.MissingPropertyRaises;
var
  LCustomer: TTestCustomer;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
  LRaised: Boolean;
begin
  LCustomer := TTestCustomer.Create;
  LEdit := TTestBindEdit.Create;
  try
    LBinding := TTBinding.Create(LCustomer);
    try
      LRaised := False;
      try
        LBinding.Bind('DoesNotExist', LEdit, 'Text');
      except
        on E: ETBindingPropertyNotFound do
          LRaised := True;
      end;
      Assert.IsTrue(LRaised,
        'Binding an unknown property must raise ETBindingPropertyNotFound');
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
    LCustomer.Free;
  end;
end;

procedure TTAbstractBindingTests.MissingConverterRaises;
var
  LOrder: TTestOrder;
  LSpin: TTestBindSpin;
  LBinding: TTBinding;
  LRaised: Boolean;
begin
  LOrder := TTestOrder.Create;
  LSpin := TTestBindSpin.Create;
  try
    LBinding := TTBinding.Create(LOrder);
    try
      LRaised := False;
      try
        LBinding.Bind('Amount', LSpin, 'Value');
      except
        on E: ETBindingConverterRequired do
          LRaised := True;
      end;
      Assert.IsTrue(LRaised,
        'Binding Double to Integer without converter must raise');
    finally
      LBinding.Free;
    end;
  finally
    LSpin.Free;
    LOrder.Free;
  end;
end;

procedure TTAbstractBindingTests.LookupApplySelectsMatchingItem;
var
  LCountry: TTestCountry;
  LList: TTList<TTestCountry>;
  LCustomer: TTestCustomerWithCountry;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LIndex: Integer;
begin
  for LIndex := 1 to 3 do
  begin
    LCountry := FContext.CreateEntity<TTestCountry>();
    LCountry.Name := Format('Country%d', [LIndex]);
    FContext.Insert<TTestCountry>(LCountry);
  end;

  LList := TTList<TTestCountry>.Create;
  LCustomer := TTestCustomerWithCountry.Create;
  LCombo := TTestBindCombo.Create;
  try
    FContext.SelectAll<TTestCountry>(LList);
    LCustomer.CountryID := LList[1].ID;

    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.BindLookup('CountryID', LCombo, LList, 'Name', 'ID');
      LBinding.Populate;
      LBinding.Apply;
      Assert.AreEqual<Integer>(3, LCombo.Items.Count);
      Assert.AreEqual<Integer>(1, LCombo.ItemIndex);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LCustomer.Free;
    LList.Free;
  end;
end;

procedure TTAbstractBindingTests.LookupRetrieveSetsEntityKey;
var
  LCountry: TTestCountry;
  LList: TTList<TTestCountry>;
  LCustomer: TTestCustomerWithCountry;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LIndex: Integer;
begin
  for LIndex := 1 to 3 do
  begin
    LCountry := FContext.CreateEntity<TTestCountry>();
    LCountry.Name := Format('Country%d', [LIndex]);
    FContext.Insert<TTestCountry>(LCountry);
  end;

  LList := TTList<TTestCountry>.Create;
  LCustomer := TTestCustomerWithCountry.Create;
  LCombo := TTestBindCombo.Create;
  try
    FContext.SelectAll<TTestCountry>(LList);

    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.BindLookup('CountryID', LCombo, LList, 'Name', 'ID');
      LBinding.Populate;
      LCombo.ItemIndex := 2;
      LBinding.Retrieve;
      Assert.AreEqual<Integer>(LList[2].ID, LCustomer.CountryID);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LCustomer.Free;
    LList.Free;
  end;
end;

procedure TTAbstractBindingTests.RepopulateRefreshesLookupItems;
var
  LCountry: TTestCountry;
  LFirstList: TTList<TTestCountry>;
  LSecondList: TTList<TTestCountry>;
  LCustomer: TTestCustomerWithCountry;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LIndex: Integer;
begin
  for LIndex := 1 to 5 do
  begin
    LCountry := FContext.CreateEntity<TTestCountry>();
    LCountry.Name := Format('Country%d', [LIndex]);
    FContext.Insert<TTestCountry>(LCountry);
  end;

  LFirstList := TTList<TTestCountry>.Create;
  LSecondList := TTList<TTestCountry>.Create;
  LCustomer := TTestCustomerWithCountry.Create;
  LCombo := TTestBindCombo.Create;
  try
    FContext.SelectAll<TTestCountry>(LFirstList);
    LSecondList.Add(LFirstList[0]);
    LSecondList.Add(LFirstList[1]);

    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.BindLookup('CountryID', LCombo, LFirstList, 'Name', 'ID');
      LBinding.Populate;
      Assert.AreEqual<Integer>(5, LCombo.Items.Count);

      LBinding.Repopulate('CountryID', LSecondList);
      Assert.AreEqual<Integer>(2, LCombo.Items.Count);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LCustomer.Free;
    LSecondList.Free;
    LFirstList.Free;
  end;
end;

procedure TTAbstractBindingTests.LookupObjectApplySelectsMatchingItem;
var
  LList: TTObjectList<TTestCountry>;
  LHolder: TTestBindHolder;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LCountry: TTestCountry;
  LIndex: Integer;
begin
  LList := TTObjectList<TTestCountry>.Create;
  LHolder := TTestBindHolder.Create;
  LCombo := TTestBindCombo.Create;
  try
    for LIndex := 1 to 3 do
    begin
      LCountry := TTestCountry.Create;
      LCountry.Name := Format('Country%d', [LIndex]);
      LList.Add(LCountry);
    end;
    LHolder.Country := LList[1];

    LBinding := TTBinding.Create(LHolder);
    try
      LBinding.BindLookup('Country', LCombo, LList, 'Name', 'ID');
      LBinding.Populate;
      LBinding.Apply;
      Assert.AreEqual<Integer>(1, LCombo.ItemIndex);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LHolder.Free;
    LList.Free;
  end;
end;

procedure TTAbstractBindingTests.LookupObjectRetrieveSetsEntityReference;
var
  LList: TTObjectList<TTestCountry>;
  LHolder: TTestBindHolder;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LCountry: TTestCountry;
  LIndex: Integer;
begin
  LList := TTObjectList<TTestCountry>.Create;
  LHolder := TTestBindHolder.Create;
  LCombo := TTestBindCombo.Create;
  try
    for LIndex := 1 to 3 do
    begin
      LCountry := TTestCountry.Create;
      LCountry.Name := Format('Country%d', [LIndex]);
      LList.Add(LCountry);
    end;

    LBinding := TTBinding.Create(LHolder);
    try
      LBinding.BindLookup('Country', LCombo, LList, 'Name', 'ID');
      LBinding.Populate;
      LCombo.ItemIndex := 2;
      LBinding.Retrieve;
      Assert.IsTrue(LHolder.Country = LList[2]);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LHolder.Free;
    LList.Free;
  end;
end;

procedure TTAbstractBindingTests.IntegrationApplyRetrieveSaveRoundTrip;
var
  LCustomer: TTestCustomer;
  LEdit: TTestBindEdit;
  LBinding: TTBinding;
  LID: TTPrimaryKey;
  LFreshContext: TTContext;
  LReloaded: TTestCustomer;
begin
  LCustomer := FContext.CreateEntity<TTestCustomer>();
  LCustomer.Name := 'Init';
  FContext.Insert<TTestCustomer>(LCustomer);
  LID := LCustomer.ID;

  LEdit := TTestBindEdit.Create;
  try
    LBinding := TTBinding.Create(LCustomer);
    try
      LBinding.Bind('Name', LEdit, 'Text');
      LBinding.Apply;
      Assert.AreEqual('Init', LEdit.Text);

      LEdit.Text := 'Changed';
      LBinding.Retrieve;
      FContext.Save<TTestCustomer>(LCustomer);
    finally
      LBinding.Free;
    end;
  finally
    LEdit.Free;
  end;

  LFreshContext := TTContext.Create(Connection);
  try
    LReloaded := LFreshContext.Get<TTestCustomer>(LID);
    Assert.AreEqual('Changed', LReloaded.Name);
  finally
    LFreshContext.Free;
  end;
end;

procedure TTAbstractBindingTests.IntegrationLookupDialogFlowRoundTrip;
var
  LFirst: TTestCustomer;
  LSecond: TTestCustomer;
  LCustomers: TTList<TTestCustomer>;
  LOrder: TTestBoundOrder;
  LEdit: TTestBindEdit;
  LCombo: TTestBindCombo;
  LBinding: TTBinding;
  LID: TTPrimaryKey;
  LExpectedCustomerID: TTPrimaryKey;
  LFreshContext: TTContext;
  LReloaded: TTestBoundOrder;
begin
  LFirst := FContext.CreateEntity<TTestCustomer>();
  LFirst.Name := 'Alpha';
  FContext.Insert<TTestCustomer>(LFirst);

  LSecond := FContext.CreateEntity<TTestCustomer>();
  LSecond.Name := 'Beta';
  FContext.Insert<TTestCustomer>(LSecond);

  LCustomers := TTList<TTestCustomer>.Create;
  LEdit := TTestBindEdit.Create;
  LCombo := TTestBindCombo.Create;
  try
    FContext.SelectAll<TTestCustomer>(LCustomers);

    LOrder := FContext.CreateEntity<TTestBoundOrder>();
    LOrder.Amount := 10;
    LOrder.Customer := LCustomers[0];
    FContext.Insert<TTestBoundOrder>(LOrder);
    LID := LOrder.ID;

    LBinding := TTBinding.Create(LOrder);
    try
      LBinding.Bind('Amount', LEdit, 'Text');
      LBinding.BindLookup('Customer', LCombo, LCustomers, 'Name', 'ID');
      LBinding.Populate;
      LBinding.Apply;

      Assert.AreEqual(FloatToStr(10), LEdit.Text);
      Assert.AreEqual<Integer>(0, LCombo.ItemIndex);

      LEdit.Text := FloatToStr(99.5);
      LCombo.ItemIndex := 1;
      LExpectedCustomerID := LCustomers[1].ID;

      LBinding.Retrieve;
      FContext.Save<TTestBoundOrder>(LOrder);
    finally
      LBinding.Free;
    end;
  finally
    LCombo.Free;
    LEdit.Free;
    LCustomers.Free;
  end;

  LFreshContext := TTContext.Create(Connection);
  try
    LReloaded := LFreshContext.Get<TTestBoundOrder>(LID);
    Assert.AreEqual(99.5, LReloaded.Amount, 0.0001);
    Assert.AreEqual<Integer>(LExpectedCustomerID, LReloaded.Customer.ID);
  finally
    LFreshContext.Free;
  end;
end;

end.
