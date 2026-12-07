(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.View.Customer;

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
  Orders.Model.Customer,
  Orders.Dialog.Customer,
  Orders.View.Base, Vcl.VirtualImageList, Vcl.BaseImageCollection,
  Vcl.ImageCollection;

type

{ TCustomerView }

  TCustomerView = class(TViewBase)
    FilterPanel: TPanel;
    CityLabel: TLabel;
    CityEdit: TEdit;
    ApplyFilterButton: TSpeedButton;
    ShowDeletedCheck: TCheckBox;
    RestoreButton: TSpeedButton;
    ApplyFilterAction: TAction;
    RestoreAction: TAction;
    procedure ShowDeletedCheckClick(Sender: TObject);
    procedure ApplyFilterActionExecute(Sender: TObject);
    procedure RestoreActionExecute(Sender: TObject);
  strict private
    FList: TTList<TCustomer>;
    FBinding: TTListViewBinding<TCustomer>;

    function GetSelectedCustomer: TCustomer;
    procedure SelectCustomer(const AID: TTPrimaryKey);

    procedure RestoreItem;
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

{ TCustomerView }

constructor TCustomerView.Create(
  const AContext: TTContext; const AParent: TWinControl);
begin
  inherited Create(AContext, AParent);
  FList := Context.CreateEntityList<TCustomer>();
  FBinding := TTListViewBinding<TCustomer>.Create(ListView);
  FBinding.AddColumn('ID');
  FBinding.AddColumn('CompanyName');
  FBinding.AddColumn('City');
  FBinding.AddColumn('Country');
  FBinding.AddColumn('Email');
end;

destructor TCustomerView.Destroy;
begin
  FBinding.Free;
  FList.Free;
  inherited Destroy;
end;

function TCustomerView.GetSelectedCustomer: TCustomer;
begin
  result := FBinding.Selected;
end;

procedure TCustomerView.LoadList;
var
  LBuilder: TTFilterBuilder<TCustomer>;
  LFilter: TTFilter;
  LCity: String;
begin
  LBuilder := Context.CreateFilterBuilder<TCustomer>();
  try
    LCity := Trim(CityEdit.Text);
    if LCity <> '' then
      LBuilder.Where('City').Like(Format('%%%s%%', [LCity]));
    if ShowDeletedCheck.Checked then
      LBuilder.IncludeDeleted;
    LFilter := LBuilder.Build;
  finally
    LBuilder.Free;
  end;

  Context.Select<TCustomer>(FList, LFilter);

  FBinding.Apply(FList);
end;

procedure TCustomerView.ApplyFilterActionExecute(Sender: TObject);
begin
  LoadList;
end;

procedure TCustomerView.ShowDeletedCheckClick(Sender: TObject);
begin
  RestoreAction.Enabled := ShowDeletedCheck.Checked;
  LoadList;
end;

procedure TCustomerView.RestoreActionExecute(Sender: TObject);
begin
  RestoreItem;
end;

procedure TCustomerView.RestoreItem;
var
  LCustomer: TCustomer;
  LMessage: String;
begin
  LCustomer := GetSelectedCustomer;
  if Assigned(LCustomer) then
  begin
    if LCustomer.DeletedAt.IsNull then
    begin
      LMessage := Format(
        'Customer "%s" is not deleted.', [LCustomer.CompanyName]);
      MessageDlg(LMessage, mtInformation, [mbOK], 0)
    end
    else
    begin
      LMessage := Format('Restore customer "%s"?', [LCustomer.CompanyName]);
      if MessageDlg(LMessage, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        Context.Undelete<TCustomer>(LCustomer);
        LoadList;
      end;
    end;
  end;
end;

procedure TCustomerView.NewItem;
var
  LCustomer: TCustomer;
begin
  LCustomer := Context.CreateEntity<TCustomer>();
  try
    if TCustomerDialog.Insert(Context, LCustomer) then
      LoadList;
  finally
    Context.FreeEntity<TCustomer>(LCustomer);
  end;
end;

procedure TCustomerView.EditItem;
var
  LCustomer: TCustomer;
  LID: TTPrimaryKey;
begin
  LCustomer := GetSelectedCustomer;
  if Assigned(LCustomer) then
  begin
    LID := LCustomer.ID;
    Context.Refresh<TCustomer>(LCustomer);
    if TCustomerDialog.Edit(Context, LCustomer) then
    begin
      LoadList;
      SelectCustomer(LID);
    end;
  end;
end;

procedure TCustomerView.SelectCustomer(const AID: TTPrimaryKey);
begin
  FBinding.Select(
    function(const ACustomer: TCustomer): Boolean
    begin
      result := ACustomer.ID = AID;
    end);
end;

procedure TCustomerView.DeleteItem;
var
  LCustomer: TCustomer;
  LMsg: String;
begin
  LCustomer := GetSelectedCustomer;
  if Assigned(LCustomer) then
  begin
    LMsg := Format('Delete customer "%s"?', [LCustomer.CompanyName]);
    if MessageDlg(LMsg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      Context.Delete<TCustomer>(LCustomer);
      LoadList;
    end;
  end;
end;

initialization
  TFrameContainer.Instance.RegisterFrame<TCustomerView>('Customers');

end.
