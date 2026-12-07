(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Expert.UI.Images;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.ImageList,
  Vcl.Graphics,
  Vcl.ImgList,
  Vcl.Controls,
  Vcl.Imaging.PngImage,
  Vcl.BaseImageCollection,
  Vcl.ImageCollection,
  Vcl.VirtualImageList,

  Trysil.Expert.UI.Themes;

type

{ TTIcon }

{$SCOPEDENUMS ON}
  TTIcon = (
    Design,
    DDL,
    Model,
    Skills,
    Api,
    Settings,
    About,
    Add,
    Edit,
    Delete,
    Up,
    Down,
    Indexes,
    Entity,
    Column,
    Tool);
{$SCOPEDENUMS OFF}

{$IF CompilerVersion < 35}

{ TGraphicArray }

  TGraphicArray = array of TGraphic;

{$ENDIF}

{ TTImagesDataModule }

  TTImagesDataModule = class(TDataModule)
  strict private
    class var FInstance: TTImagesDataModule;
    class constructor ClassCreate;
    class destructor ClassDestroy;
  strict private
    const ItemImagesSize: Integer = 16;
  strict private
    FCollection: TImageCollection;

    function TintName(const ADark: Boolean): String;
    function ResourceName(
      const AIcon: TTIcon;
      const ADark: Boolean;
      const ASize: Integer): String;
    procedure LoadIcon(const AIcon: TTIcon; const ADark: Boolean);
    procedure LoadIcons;
    function LoadGraphic(const AResourceName: String): TGraphic;
  public
    procedure AfterConstruction; override;

    function IconName(const AIcon: TTIcon; const ADark: Boolean): String;
    function CreateImageList(
      const AOwner: TComponent;
      const ASize: Integer;
      const ADark: Boolean;
      const AIcons: array of TTIcon): TVirtualImageList; overload;
    function CreateImageList(
      const AOwner: TComponent;
      const ASize: Integer;
      const AIcons: array of TTIcon): TVirtualImageList; overload;
    function CreateItemImages(const AOwner: TComponent): TVirtualImageList;
    function CreateGraphics(
      const AIcon: TTIcon; const ADark: Boolean): TGraphicArray;
    procedure FreeGraphics(var AGraphics: TGraphicArray);

    class property Instance: TTImagesDataModule read FInstance;
  end;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

const
  IconNames: array [TTIcon] of String = (
    'DESIGN',
    'DDL',
    'MODEL',
    'SKILLS',
    'API',
    'SETTINGS',
    'ABOUT',
    'ADD',
    'EDIT',
    'DELETE',
    'UP',
    'DOWN',
    'INDEXES',
    'ENTITY',
    'PROPERTY',
    'TOOL');

  IconSizes: array [0..4] of Integer = (16, 20, 24, 32, 48);

{ TTImagesDataModule }

class constructor TTImagesDataModule.ClassCreate;
begin
  FInstance := TTImagesDataModule.Create(nil);
end;

class destructor TTImagesDataModule.ClassDestroy;
begin
  FInstance.Free;
end;

procedure TTImagesDataModule.AfterConstruction;
begin
  inherited AfterConstruction;
  FCollection := TImageCollection.Create(Self);
  LoadIcons;
end;

function TTImagesDataModule.TintName(const ADark: Boolean): String;
begin
  if ADark then
    result := 'DARK'
  else
    result := 'LIGHT';
end;

function TTImagesDataModule.ResourceName(
  const AIcon: TTIcon;
  const ADark: Boolean;
  const ASize: Integer): String;
begin
  result := Format('TTE_%s_%s_%d', [
    IconNames[AIcon], TintName(ADark), ASize]);
end;

function TTImagesDataModule.IconName(
  const AIcon: TTIcon; const ADark: Boolean): String;
begin
  result := Format('Trysil.%s.%s', [IconNames[AIcon], TintName(ADark)]);
end;

procedure TTImagesDataModule.LoadIcon(
  const AIcon: TTIcon; const ADark: Boolean);
var
  LSize: Integer;
  LStream: TResourceStream;
begin
  for LSize in IconSizes do
  begin
    LStream := TResourceStream.Create(
      HInstance, ResourceName(AIcon, ADark, LSize), RT_RCDATA);
    try
      FCollection.Add(IconName(AIcon, ADark), LStream);
    finally
      LStream.Free;
    end;
  end;
end;

procedure TTImagesDataModule.LoadIcons;
var
  LIcon: TTIcon;
begin
  for LIcon := Low(TTIcon) to High(TTIcon) do
  begin
    LoadIcon(LIcon, False);
    LoadIcon(LIcon, True);
  end;
end;

function TTImagesDataModule.LoadGraphic(
  const AResourceName: String): TGraphic;
var
  LStream: TResourceStream;
begin
  result := TPngImage.Create;
  try
    LStream := TResourceStream.Create(HInstance, AResourceName, RT_RCDATA);
    try
      result.LoadFromStream(LStream);
    finally
      LStream.Free;
    end;
  except
    result.Free;
    raise;
  end;
end;

function TTImagesDataModule.CreateImageList(
  const AOwner: TComponent;
  const ASize: Integer;
  const ADark: Boolean;
  const AIcons: array of TTIcon): TVirtualImageList;
var
  LIndex: Integer;
begin
  result := TVirtualImageList.Create(AOwner);
  try
    result.ImageCollection := FCollection;
    result.Width := ASize;
    result.Height := ASize;
    for LIndex := Low(AIcons) to High(AIcons) do
      result.Add(LIndex.ToString, IconName(AIcons[LIndex], ADark));
  except
    result.Free;
    raise;
  end;
end;

function TTImagesDataModule.CreateImageList(
  const AOwner: TComponent;
  const ASize: Integer;
  const AIcons: array of TTIcon): TVirtualImageList;
begin
  result := CreateImageList(
    AOwner, ASize, TTThemingServices.Instance.IsDarkTheme, AIcons);
end;

function TTImagesDataModule.CreateItemImages(
  const AOwner: TComponent): TVirtualImageList;
begin
  result := CreateImageList(
    AOwner, ItemImagesSize, [TTIcon.Entity, TTIcon.Column, TTIcon.Tool]);
end;

function TTImagesDataModule.CreateGraphics(
  const AIcon: TTIcon; const ADark: Boolean): TGraphicArray;
var
  LIndex: Integer;
begin
  SetLength(result, Length(IconSizes));
  try
    for LIndex := Low(IconSizes) to High(IconSizes) do
      result[LIndex] := LoadGraphic(
        ResourceName(AIcon, ADark, IconSizes[LIndex]));
  except
    FreeGraphics(result);
    raise;
  end;
end;

procedure TTImagesDataModule.FreeGraphics(var AGraphics: TGraphicArray);
var
  LIndex: Integer;
begin
  for LIndex := Low(AGraphics) to High(AGraphics) do
    if Assigned(AGraphics[LIndex]) then
      AGraphics[LIndex].Free;
  AGraphics := nil;
end;

end.
