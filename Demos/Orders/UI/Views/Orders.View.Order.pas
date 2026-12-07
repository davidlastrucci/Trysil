(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.View.Order;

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
  Trysil.Filter,
  Trysil.Generics.Collections,
  Trysil.Binding.Vcl.ListView,

  Orders.FrameManager,
  Orders.Model.Order,
  Orders.Dialog.Order,
  Orders.View.Base;

type

{ TOrderView }

  TOrderView = class(TViewBase)
  strict private
    FList: TTList<TOrder>;
    FBinding: TTListViewBinding<TOrder>;

    function GetSelectedOrder: TOrder;
    procedure SelectOrder(const AID: TTPrimaryKey);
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

{ TOrderView }

constructor TOrderView.Create(
  const AContext: TTContext; const AParent: TWinControl);
begin
  inherited Create(AContext, AParent);
  FList := Context.CreateEntityList<TOrder>();
  FBinding := TTListViewBinding<TOrder>.Create(ListView);
  FBinding.AddColumn('ID');
  FBinding.AddColumn('OrderDate', 'dd/mm/yyyy');
  FBinding.AddColumn('Customer.CompanyName');
  FBinding.AddColumn('Cashed');
end;

destructor TOrderView.Destroy;
begin
  FBinding.Free;
  FList.Free;
  inherited Destroy;
end;

function TOrderView.GetSelectedOrder: TOrder;
begin
  result := FBinding.Selected;
end;

procedure TOrderView.LoadList;
begin
  Context.Select<TOrder>(FList, TTFilter.Create('', 0, 'OrderDate DESC'));
  FBinding.Apply(FList);
end;

procedure TOrderView.NewItem;
var
  LOrder: TOrder;
begin
  LOrder := Context.CreateEntity<TOrder>();
  try
    if TOrderDialog.Insert(Context, LOrder) then
      LoadList;
  finally
    Context.FreeEntity<TOrder>(LOrder);
  end;
end;

procedure TOrderView.EditItem;
var
  LOrder: TOrder;
  LID: TTPrimaryKey;
begin
  LOrder := GetSelectedOrder;
  if Assigned(LOrder) then
  begin
    LID := LOrder.ID;
    Context.Refresh<TOrder>(LOrder);
    if TOrderDialog.Edit(Context, LOrder) then
    begin
      LoadList;
      SelectOrder(LID);
    end;
  end;
end;

procedure TOrderView.SelectOrder(const AID: TTPrimaryKey);
begin
  FBinding.Select(
    function(const AOrder: TOrder): Boolean
    begin
      result := AOrder.ID = AID;
    end);
end;

procedure TOrderView.DeleteItem;
var
  LOrder: TOrder;
  LMsg: String;
begin
  LOrder := GetSelectedOrder;
  if Assigned(LOrder) then
  begin
    LMsg := Format('Delete order #%d?', [LOrder.ID]);
    if MessageDlg(LMsg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      Context.Delete<TOrder>(LOrder);
      LoadList;
    end;
  end;
end;

initialization
  TFrameContainer.Instance.RegisterFrame<TOrderView>('Orders');

end.
