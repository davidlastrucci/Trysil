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
  public
    property ID: TTPrimaryKey read FID;
    property Name: String read FName write FName;
    property VersionID: TTVersion read FVersionID;
    property Products: TTLazyList<TTestProduct> read FProducts;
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

{ TTestMeasure }

  [TTable('Measures')]
  [TSequence('MeasuresID')]
  TTestMeasure = class
  strict private
    [TColumn('ID')]
    [TPrimaryKey]
    FID: TTPrimaryKey;

    [TColumn('Stamp')]
    FStamp: TDateTime;

    [TColumn('Day')]
    FDay: TDateTime;

    [TColumn('TimeOfDay')]
    FTimeOfDay: TDateTime;

    [TColumn('LargeDecimal')]
    FLargeDecimal: Double;

    [TColumn('SmallDecimal')]
    FSmallDecimal: Double;

    [TColumn('SingleValue')]
    FSingleValue: Double;

    [TColumn('Reference')]
    FReference: TGUID;

    [TColumn('VersionID')]
    [TVersionColumn]
    FVersionID: TTVersion;
  public
    property ID: TTPrimaryKey read FID;
    property Stamp: TDateTime read FStamp write FStamp;
    property Day: TDateTime read FDay write FDay;
    property TimeOfDay: TDateTime read FTimeOfDay write FTimeOfDay;
    property LargeDecimal: Double read FLargeDecimal write FLargeDecimal;
    property SmallDecimal: Double read FSmallDecimal write FSmallDecimal;
    property SingleValue: Double read FSingleValue write FSingleValue;
    property Reference: TGUID read FReference write FReference;
    property VersionID: TTVersion read FVersionID;
  end;

implementation

end.
