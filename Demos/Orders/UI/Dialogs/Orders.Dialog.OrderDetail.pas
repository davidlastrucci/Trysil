(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.Dialog.OrderDetail;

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
  Trysil.Session,
  Trysil.Generics.Collections,
  Trysil.Binding.Attributes,

  Orders.Model.Product,
  Orders.Model.OrderDetail,
  Orders.Dialog.Base;

type

{ TOrderDetailDialog }

  TOrderDetailDialog = class(TDialogBase)
    ProductLabel: TLabel;
    [TBindLookup('Product', 'Description', 'ID')]
    ProductCombo: TComboBox;
    [TBind('Quantity', 'Text')]
    QuantityEdit: TLabeledEdit;
    [TBind('Price', 'Text')]
    PriceEdit: TLabeledEdit;
    procedure ProductComboChange(Sender: TObject);
  strict private
    FOrderDetail: TOrderDetail;
    FSession: TTSession<TOrderDetail>;
    FProducts: TTList<TProduct>;

    procedure FormCloseQuery(Sender: TObject; var ACanClose: Boolean);

    class function ShowDialog(
      const AContext: TTContext;
      const AOrderDetail: TOrderDetail;
      const ASession: TTSession<TOrderDetail>;
      const ACaption: String): Boolean; static;
  strict protected
    function GetEntity: TObject; override;
    procedure SetupLookups; override;
    procedure ApplyEntity; override;
  public
    constructor Create(
      const AContext: TTContext;
      const AOrderDetail: TOrderDetail;
      const ASession: TTSession<TOrderDetail>); reintroduce;
    destructor Destroy; override;

    procedure AfterConstruction; override;

    class function Insert(
      const AContext: TTContext;
      const AOrderDetail: TOrderDetail;
      const ASession: TTSession<TOrderDetail>): Boolean;
    class function Edit(
      const AContext: TTContext;
      const AOrderDetail: TOrderDetail;
      const ASession: TTSession<TOrderDetail>): Boolean;
  end;

implementation

{$R *.dfm}

{ TOrderDetailDialog }

constructor TOrderDetailDialog.Create(
  const AContext: TTContext;
  const AOrderDetail: TOrderDetail;
  const ASession: TTSession<TOrderDetail>);
begin
  inherited Create(AContext);
  FOrderDetail := AOrderDetail;
  FSession := ASession;
  FProducts := Context.CreateEntityList<TProduct>();
end;

destructor TOrderDetailDialog.Destroy;
begin
  FProducts.Free;
  inherited Destroy;
end;

procedure TOrderDetailDialog.AfterConstruction;
begin
  inherited AfterConstruction;
  OnCloseQuery := FormCloseQuery;
end;

procedure TOrderDetailDialog.SetupLookups;
begin
  Context.Select<TProduct>(FProducts, TTFilter.Create('', 0, 'Description'));
  Binding.SetLookupSource('Product', FProducts);
end;

procedure TOrderDetailDialog.FormCloseQuery(
  Sender: TObject; var ACanClose: Boolean);
begin
  if (ModalResult = mrOk) and (ProductCombo.ItemIndex < 0) then
  begin
    MessageDlg('Please select a product.', mtWarning, [mbOK], 0);
    ACanClose := False;
  end;
end;

procedure TOrderDetailDialog.ProductComboChange(Sender: TObject);
var
  LProduct: TProduct;
begin
  if ProductCombo.ItemIndex >= 0 then
  begin
    LProduct := TProduct(ProductCombo.Items.Objects[ProductCombo.ItemIndex]);
    PriceEdit.Text := LProduct.Price.ToString();
  end;
end;

class function TOrderDetailDialog.ShowDialog(
  const AContext: TTContext;
  const AOrderDetail: TOrderDetail;
  const ASession: TTSession<TOrderDetail>;
  const ACaption: String): Boolean;
var
  LDialog: TOrderDetailDialog;
begin
  LDialog := TOrderDetailDialog.Create(AContext, AOrderDetail, ASession);
  try
    LDialog.Caption := ACaption;
    result := LDialog.Execute;
  finally
    LDialog.Free;
  end;
end;

class function TOrderDetailDialog.Insert(
  const AContext: TTContext;
  const AOrderDetail: TOrderDetail;
  const ASession: TTSession<TOrderDetail>): Boolean;
begin
  result := ShowDialog(AContext, AOrderDetail, ASession, 'New detail');
end;

class function TOrderDetailDialog.Edit(
  const AContext: TTContext;
  const AOrderDetail: TOrderDetail;
  const ASession: TTSession<TOrderDetail>): Boolean;
begin
  result := ShowDialog(AContext, AOrderDetail, ASession, 'Edit detail');
end;

function TOrderDetailDialog.GetEntity: TObject;
begin
  result := FOrderDetail;
end;

procedure TOrderDetailDialog.ApplyEntity;
begin
  FSession.Save(FOrderDetail);
end;

end.
