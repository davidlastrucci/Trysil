(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.View.Brand;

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
  Trysil.Context,
  Trysil.Generics.Collections,
  Trysil.Binding.Vcl.ListView,

  Orders.FrameManager,
  Orders.Model.Brand,
  Orders.Dialog.Brand,
  Orders.View.Base, Vcl.VirtualImageList, Vcl.BaseImageCollection,
  Vcl.ImageCollection;

type

{ TBrandView }

  TBrandView = class(TViewBase)
  strict private
    FList: TTList<TBrand>;
    FBinding: TTListViewBinding<TBrand>;

    function GetSelectedBrand: TBrand;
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

{ TBrandView }

constructor TBrandView.Create(
  const AContext: TTContext; const AParent: TWinControl);
begin
  inherited Create(AContext, AParent);
  FList := Context.CreateEntityList<TBrand>();
  FBinding := TTListViewBinding<TBrand>.Create(ListView);
  FBinding.AddColumn('ID');
  FBinding.AddColumn('Description');
end;

destructor TBrandView.Destroy;
begin
  FBinding.Free;
  FList.Free;
  inherited Destroy;
end;

function TBrandView.GetSelectedBrand: TBrand;
begin
  result := FBinding.Selected;
end;

procedure TBrandView.LoadList;
begin
  Context.SelectAll<TBrand>(FList);
  FBinding.Apply(FList);
end;

procedure TBrandView.NewItem;
var
  LBrand: TBrand;
begin
  LBrand := Context.CreateEntity<TBrand>();
  try
    if TBrandDialog.Insert(Context, LBrand) then
      LoadList;
  finally
    Context.FreeEntity<TBrand>(LBrand);
  end;
end;

procedure TBrandView.EditItem;
var
  LBrand: TBrand;
begin
  LBrand := GetSelectedBrand;
  if Assigned(LBrand) then
  begin
    Context.Refresh<TBrand>(LBrand);
    if TBrandDialog.Edit(Context, LBrand) then
      LoadList;
  end;
end;

procedure TBrandView.DeleteItem;
var
  LBrand: TBrand;
  LMsg: String;
begin
  LBrand := GetSelectedBrand;
  if Assigned(LBrand) then
  begin
    LMsg := Format('Delete brand "%s"?', [LBrand.Description]);
    if MessageDlg(LMsg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      Context.Delete<TBrand>(LBrand);
      LoadList;
    end;
  end;
end;

initialization
  TFrameContainer.Instance.RegisterFrame<TBrandView>('Brands');

end.
