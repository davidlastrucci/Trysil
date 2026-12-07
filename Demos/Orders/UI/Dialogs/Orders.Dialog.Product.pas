(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.Dialog.Product;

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
  Trysil.Filter,
  Trysil.Generics.Collections,
  Trysil.Binding.Attributes,

  Orders.Model.Brand,
  Orders.Model.Product,
  Orders.Dialog.Base;

type

{ TProductDialog }

  TProductDialog = class(TDialogBase)
    [TBind('Description', 'Text')]
    DescriptionEdit: TLabeledEdit;
    BrandLabel: TLabel;
    [TBindLookup('Brand', 'Description', 'ID')]
    BrandCombo: TComboBox;
    [TBind('Price', 'Text')]
    PriceEdit: TLabeledEdit;
  strict private
    FProduct: TProduct;
    FBrands: TTList<TBrand>;

    class function ShowDialog(
      const AContext: TTContext;
      const AProduct: TProduct;
      const ACaption: String): Boolean; static;
  strict protected
    function GetEntity: TObject; override;
    procedure SetupLookups; override;
    procedure ApplyEntity; override;
  public
    constructor Create(const AContext: TTContext); override;
    destructor Destroy; override;

    class function Insert(
      const AContext: TTContext; const AProduct: TProduct): Boolean;
    class function Edit(
      const AContext: TTContext; const AProduct: TProduct): Boolean;
  end;

implementation

{$R *.dfm}

{ TProductDialog }

constructor TProductDialog.Create(const AContext: TTContext);
begin
  inherited Create(AContext);
  FBrands := Context.CreateEntityList<TBrand>();
end;

destructor TProductDialog.Destroy;
begin
  FBrands.Free;
  inherited Destroy;
end;

procedure TProductDialog.SetupLookups;
begin
  Context.Select<TBrand>(FBrands, TTFilter.Create('', 0, 'Description'));
  Binding.SetLookupSource('Brand', FBrands);
end;

class function TProductDialog.ShowDialog(
  const AContext: TTContext;
  const AProduct: TProduct;
  const ACaption: String): Boolean;
var
  LDialog: TProductDialog;
begin
  LDialog := TProductDialog.Create(AContext);
  try
    LDialog.Caption := ACaption;
    LDialog.FProduct := AProduct;
    result := LDialog.Execute;
  finally
    LDialog.Free;
  end;
end;

class function TProductDialog.Insert(
  const AContext: TTContext; const AProduct: TProduct): Boolean;
begin
  result := ShowDialog(AContext, AProduct, 'New product');
end;

class function TProductDialog.Edit(
  const AContext: TTContext; const AProduct: TProduct): Boolean;
begin
  result := ShowDialog(AContext, AProduct, 'Edit product');
end;

function TProductDialog.GetEntity: TObject;
begin
  result := FProduct;
end;

procedure TProductDialog.ApplyEntity;
begin
  Context.Save<TProduct>(FProduct);
end;

end.
