(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.View.Product;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.UITypes,
  System.Actions,
  System.ImageList,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ActnList,
  Vcl.ComCtrls,
  Vcl.Buttons,
  Vcl.ImgList,
  Trysil.Types,
  Trysil.Context,
  Trysil.Generics.Collections,
  Trysil.Binding.Vcl.ListView,

  Orders.FrameManager,
  Orders.Model.Product,
  Orders.Dialog.Product,
  Orders.View.Base;

type

{ TProductView }

  TProductView = class(TViewBase)
  strict private
    FList: TTList<TProduct>;
    FBinding: TTListViewBinding<TProduct>;

    function GetSelectedProduct: TProduct;
    procedure SelectProduct(const AID: TTPrimaryKey);
  strict protected
    procedure LoadList; override;
    procedure NewItem; override;
    procedure EditItem; override;
    procedure DeleteItem; override;
  public
    constructor Create(
      const AContext: TTContext; const AParent: TWinControl); override;
    destructor Destroy; override;
  end;

implementation

{$R *.dfm}

{ TProductView }

constructor TProductView.Create(
  const AContext: TTContext; const AParent: TWinControl);
begin
  inherited Create(AContext, AParent);
  FList := Context.CreateEntityList<TProduct>();
  FBinding := TTListViewBinding<TProduct>.Create(ListView);
  FBinding.AddColumn('ID');
  FBinding.AddColumn('Description');
  FBinding.AddColumn('Price', '#,##0.00');
end;

destructor TProductView.Destroy;
begin
  FBinding.Free;
  FList.Free;
  inherited Destroy;
end;

function TProductView.GetSelectedProduct: TProduct;
begin
  result := FBinding.Selected;
end;

procedure TProductView.LoadList;
begin
  Context.SelectAll<TProduct>(FList);
  FBinding.Apply(FList);
end;

procedure TProductView.NewItem;
var
  LProduct: TProduct;
begin
  LProduct := Context.CreateEntity<TProduct>();
  try
    if TProductDialog.Insert(Context, LProduct) then
      LoadList;
  finally
    Context.FreeEntity<TProduct>(LProduct);
  end;
end;

procedure TProductView.EditItem;
var
  LProduct: TProduct;
  LID: TTPrimaryKey;
begin
  LProduct := GetSelectedProduct;
  if Assigned(LProduct) then
  begin
    LID := LProduct.ID;
    Context.Refresh<TProduct>(LProduct);
    if TProductDialog.Edit(Context, LProduct) then
    begin
      LoadList;
      SelectProduct(LID);
    end;
  end;
end;

procedure TProductView.SelectProduct(const AID: TTPrimaryKey);
begin
  FBinding.Select(
    function(const AProduct: TProduct): Boolean
    begin
      result := AProduct.ID = AID;
    end);
end;

procedure TProductView.DeleteItem;
var
  LProduct: TProduct;
  LMsg: String;
begin
  LProduct := GetSelectedProduct;
  if Assigned(LProduct) then
  begin
    LMsg := Format('Delete product "%s"?', [LProduct.Description]);
    if MessageDlg(LMsg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      Context.Delete<TProduct>(LProduct);
      LoadList;
    end;
  end;
end;

initialization
  TFrameContainer.Instance.RegisterFrame<TProductView>('Products');

end.
