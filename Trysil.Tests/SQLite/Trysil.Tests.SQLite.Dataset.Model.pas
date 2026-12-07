(*

  Trysil
  Copyright (c) David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Tests.SQLite.Dataset.Model;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  System.Classes,
  System.SysUtils,

  Trysil.Types,
  Trysil.Attributes,
  Trysil.Validation.Attributes,
  Trysil.Generics.Collections,
  Trysil.Lazy;

type

  TTestProduct = class;

{ TTestCategory }

  [TTable('Categories')]
  [TSequence('CategoriesID')]
  TTestCategory = class
  strict private
    [TColumn('ID')]
    [TPrimaryKey]
    FID: TTPrimaryKey;

    [TColumn('Name')]
    [TRequired]
    [TMaxLength(50)]
    FName: String;

    [TColumn('VersionID')]
    [TVersionColumn]
    FVersionID: TTVersion;

    [TDetailColumn('ID', 'CategoryID')]
    FProducts: TTLazyList<TTestProduct>;

    [TDetailColumn('ID', 'CategoryID')]
    FOtherProducts: TTLazyList<TTestProduct>;

    function GetProducts: TTList<TTestProduct>;
    function GetOtherProducts: TTList<TTestProduct>;
  public
    property ID: TTPrimaryKey read FID;
    property Name: String read FName write FName;
    property VersionID: TTVersion read FVersionID;
    property Products: TTList<TTestProduct> read GetProducts;
    property OtherProducts: TTList<TTestProduct> read GetOtherProducts;
  end;

{ TTestEagerCategory }

  [TTable('Categories')]
  [TSequence('CategoriesID')]
  TTestEagerCategory = class
  strict private
    [TColumn('ID')]
    [TPrimaryKey]
    FID: TTPrimaryKey;

    [TColumn('Name')]
    FName: String;

    [TColumn('VersionID')]
    [TVersionColumn]
    FVersionID: TTVersion;

    [TDetailColumn('ID', 'CategoryID')]
    FProducts: TTObjectList<TTestProduct>;
  public
    constructor Create;
    destructor Destroy; override;

    property ID: TTPrimaryKey read FID;
    property Name: String read FName write FName;
    property VersionID: TTVersion read FVersionID;
    property Products: TTObjectList<TTestProduct> read FProducts;
  end;

{ TTestProduct }

  [TTable('Products')]
  [TSequence('ProductsID')]
  TTestProduct = class
  strict private
    [TColumn('ID')]
    [TPrimaryKey]
    FID: TTPrimaryKey;

    [TColumn('Code')]
    [TRequired]
    [TMaxLength(20)]
    FCode: String;

    [TColumn('Description')]
    [TRequired]
    [TMaxLength(100)]
    FDescription: String;

    [TColumn('Quantity')]
    FQuantity: Integer;

    [TColumn('Weight')]
    FWeight: Double;

    [TColumn('Price')]
    FPrice: Currency;

    [TColumn('ExpiryDate')]
    FExpiryDate: TTNullable<TDateTime>;

    [TColumn('Active')]
    FActive: Boolean;

    [TColumn('Notes')]
    FNotes: TTNullable<String>;

    [TColumn('CategoryID')]
    FCategory: TTLazy<TTestCategory>;

    [TColumn('VersionID')]
    [TVersionColumn]
    FVersionID: TTVersion;
  public
    property ID: TTPrimaryKey read FID;
    property Code: String read FCode write FCode;
    property Description: String read FDescription write FDescription;
    property Quantity: Integer read FQuantity write FQuantity;
    property Weight: Double read FWeight write FWeight;
    property Price: Currency read FPrice write FPrice;
    property ExpiryDate: TTNullable<TDateTime>
      read FExpiryDate write FExpiryDate;
    property Active: Boolean read FActive write FActive;
    property Notes: TTNullable<String> read FNotes write FNotes;
    property Category: TTLazy<TTestCategory> read FCategory;
    property VersionID: TTVersion read FVersionID;
  end;

implementation

{ TTestCategory }

function TTestCategory.GetProducts: TTList<TTestProduct>;
begin
  result := FProducts.List;
end;

function TTestCategory.GetOtherProducts: TTList<TTestProduct>;
begin
  result := FOtherProducts.List;
end;

{ TTestEagerCategory }

constructor TTestEagerCategory.Create;
begin
  inherited Create;
  FProducts := TTObjectList<TTestProduct>.Create(True);
end;

destructor TTestEagerCategory.Destroy;
begin
  FProducts.Free;
  inherited Destroy;
end;

end.
