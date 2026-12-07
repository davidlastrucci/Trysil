(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Demo.MainForm;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Variants,
  System.Classes,
  System.ImageList,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.AppEvnts,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ImgList,
  Vcl.ComCtrls,
  Vcl.WinXCtrls,
  FireDAC.ConsoleUI.Wait,
  FireDAC.VCLUI.Wait,
  Trysil.Filter,
  Trysil.Data,
  Trysil.Data.FireDAC.ConnectionPool,
  Trysil.Data.FireDAC.SqlServer,
  Trysil.Context,
  Trysil.Generics.Collections,
  Trysil.Binding.Attributes,
  Trysil.Binding.Vcl.ListView,

  Demo.Config,
  Demo.Model,
  Demo.EditDialog;

type

{ TMainForm }

  TMainForm = class(TForm)
    Toolbar: TPanel;
    OpenButton: TButton;
    Bevel: TBevel;
    InsertButton: TButton;
    EditButton: TButton;
    DeleteButton: TButton;
    SearchTextbox: TSearchBox;
    ImageList: TImageList;
    [TBindColumn('ID')]
    [TBindColumn('Firstname')]
    [TBindColumn('Lastname')]
    [TBindColumn('Company')]
    [TBindColumn('Email')]
    [TBindColumn('Phone')]
    MasterDataListView: TListView;
    StatusBar: TPanel;
    SelectedPanel: TPanel;
    CounterPanel: TPanel;
    ApplicationEvents: TApplicationEvents;
    procedure ApplicationEventsIdle(Sender: TObject; var Done: Boolean);
    procedure OpenButtonClick(Sender: TObject);
    procedure InsertButtonClick(Sender: TObject);
    procedure EditButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
    procedure SearchTextboxInvokeSearch(Sender: TObject);
    procedure MasterDataListViewDblClick(Sender: TObject);
    procedure MasterDataListViewSelectItem(
      Sender: TObject; Item: TListItem; Selected: Boolean);
  strict private
    FConfig: TConfig;
    FConnection: TTConnection;
    FContext: TTContext;
    FMasterData: TTList<TTMasterData>;
    FBinding: TTListViewBinding<TTMasterData>;

    function SearchPredicate: TTPredicate<TTMasterData>;
    procedure ShowSelected;
    procedure RefreshListView;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure AfterConstruction; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

{ TMainForm }

constructor TMainForm.Create(AOwner: TComponent);
var
  LConnection: TConnectionConfig;
begin
  inherited Create(AOwner);
  TTFireDACConnectionPool.Instance.Config.Enabled := True;

  FConfig := TConfig.Create;
  for LConnection in FConfig.Connections do
    TTSqlServerConnection.RegisterConnection(
      LConnection.Name,
      LConnection.Server,
      LConnection.Username,
      LConnection.Password,
      LConnection.DatabaseName);

  FConnection := TTSqlServerConnection.Create('Test');
  FContext := TTContext.Create(FConnection);

  FMasterData := TTList<TTMasterData>.Create;
end;

destructor TMainForm.Destroy;
begin
  if Assigned(FBinding) then
    FBinding.Free;
  FMasterData.Free;
  FContext.Free;
  FConnection.Free;
  FConfig.Free;
  inherited Destroy;
end;

procedure TMainForm.AfterConstruction;
begin
  inherited AfterConstruction;
  FBinding := TTListViewBinding<TTMasterData>.Create(
    Self, MasterDataListView);
end;

procedure TMainForm.ApplicationEventsIdle(Sender: TObject; var Done: Boolean);
var
  LEntity: TTMasterData;
begin
  if Assigned(FBinding) then
  begin
    LEntity := FBinding.Selected;
    EditButton.Enabled := Assigned(LEntity);
    DeleteButton.Enabled := Assigned(LEntity);
  end;
  Done := True;
end;

procedure TMainForm.MasterDataListViewSelectItem(
  Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  ShowSelected;
end;

procedure TMainForm.MasterDataListViewDblClick(Sender: TObject);
begin
  EditButton.Click;
end;

procedure TMainForm.ShowSelected;
begin
  SelectedPanel.Caption := '';
  if Assigned(FBinding.Selected) then
    SelectedPanel.Caption := FBinding.Selected.ToString();
end;

function TMainForm.SearchPredicate: TTPredicate<TTMasterData>;
var
  LSearchText: String;
begin
  LSearchText := SearchTextbox.Text.ToLower();
  result := function(const AItem: TTMasterData): Boolean
  begin
    result := LSearchText.IsEmpty or
      AItem.Firstname.ToLower().Contains(LSearchText) or
      AItem.Lastname.ToLower().Contains(LSearchText) or
      AItem.Company.ToLower().Contains(LSearchText) or
      AItem.Email.ToLower().Contains(LSearchText) or
      AItem.Phone.ToLower().Contains(LSearchText);
  end;
end;

procedure TMainForm.RefreshListView;
var
  LPredicate: TTPredicate<TTMasterData>;
  LFound: TTList<TTMasterData>;
  LEntity: TTMasterData;
begin
  LPredicate := SearchPredicate;
  LFound := TTList<TTMasterData>.Create;
  try
    for LEntity in FMasterData do
      if LPredicate(LEntity) then
        LFound.Add(LEntity);
    FBinding.Apply(LFound);
    CounterPanel.Caption := Format('%d di %d', [
      LFound.Count, FMasterData.Count]);
  finally
    LFound.Free;
  end;
  ShowSelected;
end;

procedure TMainForm.OpenButtonClick(Sender: TObject);
begin
  FContext.SelectAll<TTMasterData>(FMasterData);
  RefreshListView;
end;

procedure TMainForm.SearchTextboxInvokeSearch(Sender: TObject);
begin
  RefreshListView;
end;

procedure TMainForm.InsertButtonClick(Sender: TObject);
begin
  if TEditDialog.Insert(FContext, FMasterData) then
    RefreshListView;
end;

procedure TMainForm.EditButtonClick(Sender: TObject);
var
  LEntity: TTMasterData;
begin
  LEntity := FBinding.Selected;
  if Assigned(LEntity) then
    if TEditDialog.Edit(FContext, FMasterData, LEntity) then
      RefreshListView;
end;

procedure TMainForm.DeleteButtonClick(Sender: TObject);
var
  LEntity: TTMasterData;
begin
  LEntity := FBinding.Selected;
  if Assigned(LEntity) then
    if Application.MessageBox(
      PChar(Format('Eliminare "%s"?', [LEntity.ToString()])),
      'Conferma',
      MB_ICONQUESTION + MB_YESNO + MB_DEFBUTTON2) = IDYES then
    begin
      FContext.Delete<TTMasterData>(LEntity);
      FMasterData.Remove(LEntity);
      RefreshListView;
    end;
end;

end.
