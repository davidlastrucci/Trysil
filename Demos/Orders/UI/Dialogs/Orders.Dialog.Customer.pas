(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.Dialog.Customer;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Mask,

  Trysil.Context,
  Trysil.Binding.Attributes,

  Orders.Model.Customer,
  Orders.Dialog.Base;

type

{ TCustomerDialog }

  TCustomerDialog = class(TDialogBase)
    [TBind('CompanyName', 'Text')]
    CompanyNameEdit: TLabeledEdit;
    [TBind('Address', 'Text')]
    AddressEdit: TLabeledEdit;
    [TBind('City', 'Text')]
    CityEdit: TLabeledEdit;
    [TBind('Region', 'Text')]
    RegionEdit: TLabeledEdit;
    [TBind('PostalCode', 'Text')]
    PostalCodeEdit: TLabeledEdit;
    [TBind('Country', 'Text')]
    CountryEdit: TLabeledEdit;
    [TBind('Email', 'Text')]
    EmailEdit: TLabeledEdit;
  strict private
    FCustomer: TCustomer;

    class function ShowDialog(
      const AContext: TTContext;
      const ACustomer: TCustomer;
      const ACaption: String): Boolean; static;
  strict protected
    function GetEntity: TObject; override;
    procedure ApplyEntity; override;
  public
    class function Insert(
      const AContext: TTContext; const ACustomer: TCustomer): Boolean;
    class function Edit(
      const AContext: TTContext; const ACustomer: TCustomer): Boolean;
  end;

implementation

{$R *.dfm}

{ TCustomerDialog }

class function TCustomerDialog.ShowDialog(
  const AContext: TTContext;
  const ACustomer: TCustomer;
  const ACaption: String): Boolean;
var
  LDialog: TCustomerDialog;
begin
  LDialog := TCustomerDialog.Create(AContext);
  try
    LDialog.Caption := ACaption;
    LDialog.FCustomer := ACustomer;
    result := LDialog.Execute;
  finally
    LDialog.Free;
  end;
end;

class function TCustomerDialog.Insert(
  const AContext: TTContext; const ACustomer: TCustomer): Boolean;
begin
  result := ShowDialog(AContext, ACustomer, 'New customer');
end;

class function TCustomerDialog.Edit(
  const AContext: TTContext; const ACustomer: TCustomer): Boolean;
begin
  result := ShowDialog(AContext, ACustomer, 'Edit customer');
end;

function TCustomerDialog.GetEntity: TObject;
begin
  result := FCustomer;
end;

procedure TCustomerDialog.ApplyEntity;
begin
  Context.Save<TCustomer>(FCustomer);
end;

end.
