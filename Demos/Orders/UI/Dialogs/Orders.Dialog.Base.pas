(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Orders.Dialog.Base;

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

  Trysil.Context,
  Trysil.Binding;

type

{ TDialogBase }

  TDialogBase = class(TForm)
    ContentPanel: TPanel;
    ButtonPanel: TPanel;
    OkButton: TButton;
    CancelButton: TButton;
    procedure OkButtonClick(Sender: TObject);
  strict private
    FContext: TTContext;
    FBinding: TTBinding;
  strict protected
    function GetEntity: TObject; virtual; abstract;
    procedure SetupLookups; virtual;
    procedure LoadFromEntity; virtual;
    procedure SaveToEntity; virtual;
    procedure ApplyEntity; virtual; abstract;

    function Execute: Boolean;

    property Binding: TTBinding read FBinding;
  public
    constructor Create(const AContext: TTContext); reintroduce; virtual;
    destructor Destroy; override;

    property Context: TTContext read FContext;
  end;

implementation

{$R *.dfm}

{ TDialogBase }

constructor TDialogBase.Create(const AContext: TTContext);
begin
  inherited Create(nil);
  FContext := AContext;
end;

destructor TDialogBase.Destroy;
begin
  FBinding.Free;
  inherited Destroy;
end;

procedure TDialogBase.SetupLookups;
begin
end;

procedure TDialogBase.LoadFromEntity;
begin
end;

procedure TDialogBase.SaveToEntity;
begin
end;

function TDialogBase.Execute: Boolean;
begin
  FBinding := TTBinding.Create(GetEntity, Self);
  SetupLookups;
  FBinding.Populate;
  FBinding.Apply;
  LoadFromEntity;
  result := (ShowModal = mrOk);
end;

procedure TDialogBase.OkButtonClick(Sender: TObject);
begin
  FBinding.Retrieve;
  SaveToEntity;
  ApplyEntity;
  ModalResult := mrOk;
end;

end.
