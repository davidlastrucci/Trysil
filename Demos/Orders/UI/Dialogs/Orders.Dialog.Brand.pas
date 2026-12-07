(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.Dialog.Brand;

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
  Vcl.ExtDlgs,
  Vcl.Mask,

  Trysil.Context,
  Trysil.Binding.Attributes,

  Orders.Model.Brand,
  Orders.Dialog.Base;

type

{ TBrandDialog }

  TBrandDialog = class(TDialogBase)
    [TBind('Description', 'Text')]
    DescriptionEdit: TLabeledEdit;
  strict private
    FBrand: TBrand;

    class function ShowDialog(
      const AContext: TTContext;
      const ABrand: TBrand;
      const ACaption: String): Boolean; static;
  strict protected
    function GetEntity: TObject; override;
    procedure ApplyEntity; override;
  public
    class function Insert(
      const AContext: TTContext; const ABrand: TBrand): Boolean;
    class function Edit(
      const AContext: TTContext; const ABrand: TBrand): Boolean;
  end;

implementation

{$R *.dfm}

{ TBrandDialog }

class function TBrandDialog.ShowDialog(
  const AContext: TTContext;
  const ABrand: TBrand;
  const ACaption: String): Boolean;
var
  LDialog: TBrandDialog;
begin
  LDialog := TBrandDialog.Create(AContext);
  try
    LDialog.Caption := ACaption;
    LDialog.FBrand := ABrand;
    result := LDialog.Execute;
  finally
    LDialog.Free;
  end;
end;

class function TBrandDialog.Insert(
  const AContext: TTContext; const ABrand: TBrand): Boolean;
begin
  result := ShowDialog(AContext, ABrand, 'New brand');
end;

class function TBrandDialog.Edit(
  const AContext: TTContext; const ABrand: TBrand): Boolean;
begin
  result := ShowDialog(AContext, ABrand, 'Edit brand');
end;

function TBrandDialog.GetEntity: TObject;
begin
  result := FBrand;
end;

procedure TBrandDialog.ApplyEntity;
begin
  Context.Save<TBrand>(FBrand);
end;

end.
