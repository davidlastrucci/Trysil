(*

  Trysil
  Copyright © David Lastrucci
  All rights reserved

  Trysil - Operation ORM (World War II)
  http://codenames.info/operation/orm/

*)
unit Trysil.Dataset;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.Generics.Defaults,
  System.TypInfo,
  System.Rtti,
  System.Variants,
  Data.DB,
  Data.FmtBcd,
  Data.SqlTimSt,

  Trysil.Types,
  Trysil.Exceptions,
  Trysil.Consts,
  Trysil.Rtti,
  Trysil.Filter,
  Trysil.Mapping,
  Trysil.Metadata,
  Trysil.Generics.Collections,
  Trysil.Context,
  Trysil.Session,
  Trysil.Lazy,
  Trysil.Binding.Attributes;

type

{ TTDatasetBlobStream }

  TTDatasetBlobStream = class(TMemoryStream)
  strict private
    FField: TField;
    FColumnMap: TTColumnMap;
    FEntity: TObject;
    FMode: TBlobStreamMode;
    FModified: Boolean;

    procedure WriteBytes(const ABytes: TBytes);
    procedure SetStringValue(const AValue: String);
    procedure LoadFromEntity;
    procedure SaveToEntity;
  public
    constructor Create(
      const AField: TField;
      const AColumnMap: TTColumnMap;
      const AEntity: TObject;
      const AMode: TBlobStreamMode);
    destructor Destroy; override;

    function Write(const Buffer; Count: Longint): Longint; override;
  end;

{ TTDatasetRecInfo }

  PTTDatasetRecInfo = ^TTDatasetRecInfo;
  TTDatasetRecInfo = record
    RecordIndex: Integer;
    BookmarkFlag: TBookmarkFlag;
  end;

  TTCustomDataset = class;

{ TTDatasetMasterLink }

  TTDatasetMasterLink = class(TDataLink)
  strict private
    FDetail: TTCustomDataset;
  strict protected
    procedure ActiveChanged; override;
    procedure CheckBrowseMode; override;
    procedure RecordChanged(Field: TField); override;
  public
    constructor Create(const ADetail: TTCustomDataset);
  end;

{ TTCustomDataset }

  TTCustomDataset = class(TDataset)
  strict private
    FDetails: TList<TTCustomDataset>;
  protected
    procedure AddDetail(const ADetail: TTCustomDataset);
    procedure RemoveDetail(const ADetail: TTCustomDataset);
    function HasDetails: Boolean;
    procedure CheckDetailsBrowseMode;
    procedure ApplyDetailsChanges;

    procedure MasterActiveChanged; virtual; abstract;
    procedure MasterCheckBrowseMode; virtual; abstract;
    procedure MasterRecordChanged; virtual; abstract;
    procedure ApplyDetailChanges; virtual; abstract;
    procedure DetachMaster; virtual; abstract;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

{ TTDatasetDetailSource<T> }

  TTDatasetDetailSource<T: class> = record
  strict private
    FList: TTList<T>;
    FColumnName: String;
    FMasterKey: TTPrimaryKey;
  public
    constructor Create(
      const AList: TTList<T>;
      const AColumnName: String;
      const AMasterKey: TTPrimaryKey);

    property List: TTList<T> read FList;
    property ColumnName: String read FColumnName;
    property MasterKey: TTPrimaryKey read FMasterKey;
  end;

{ TTDatasetDetailGetter<M, D> }

  TTDatasetDetailGetter<M: class; D: class> =
    reference to function(const AMaster: M): TTList<D>;

{ TTDataset<T> }

  TTDataset<T: class> = class(TTCustomDataset)
  strict private
    FContext: TTContext;
    FFilter: TTFilter;
    FEntities: TTList<T>;
    FSession: TTSession<T>;
    FTableMap: TTTableMap;
    FTableMetadata: TTTableMetadata;
    FFieldColumnMap: TDictionary<String, TTColumnMap>;
    FRttiContext: TRttiContext;
    FPropertyFields: TDictionary<String, TRttiProperty>;
    FEditingEntity: T;
    FEditingIndex: Integer;
    FRecordIndex: Integer;
    FScanIndex: Integer;
    FPredicate: TTPredicate<T>;
    FComparison: TComparison<T>;
    FOwnsEntities: Boolean;
    FIsDetail: Boolean;
    FMaster: TTCustomDataset;
    FMasterSource: TDataSource;
    FMasterLink: TTDatasetMasterLink;
    FDetailSource: TFunc<TTDatasetDetailSource<T>>;
    FCurrentList: TTList<T>;
    FDetailColumnName: String;
    FMasterKey: TTPrimaryKey;
    FReopen: Boolean;
    FIsOpen: Boolean;

    function GetRecInfo(ABuffer: TRecBuf): PTTDatasetRecInfo;
    function IsEditingRecord(const ARecInfo: PTTDatasetRecInfo): Boolean;
    function GetActiveEntity: T;
    procedure FreeEditingEntity;
    function GetPrimaryKey(const AEntity: T): TTPrimaryKey;
    function GetActivePrimaryKey: TTPrimaryKey;
    function FindEntityIndex(const APrimaryKey: TTPrimaryKey): Integer;
    procedure GotoPrimaryKey(const APrimaryKey: TTPrimaryKey);
    function FindRecordIndex(
      const AKeyFields: String;
      const AKeyValues: Variant;
      const AOptions: TLocateOptions): Integer;
    function ScanRecords(
      const AFields: TList<TField>;
      const AKeyValues: Variant;
      const AOptions: TLocateOptions): Integer;
    function MatchesRecord(
      const AFields: TList<TField>;
      const AKeyValues: Variant;
      const AOptions: TLocateOptions): Boolean;
    function MatchesField(
      const AField: TField;
      const AKeyValue: Variant;
      const AOptions: TLocateOptions): Boolean;
    function MatchesText(
      const AText: String;
      const AKeyValue: Variant;
      const AOptions: TLocateOptions): Boolean;
    function ReadRecordValues(
      const AIndex: Integer; const AResultFields: String): Variant;
    procedure GotoRecordIndex(const AIndex: Integer);
    function IsVisible(const AIndex: Integer): Boolean;
    function NextVisible(const AIndex: Integer): Integer;
    function PriorVisible(const AIndex: Integer): Integer;
    function MoveToRecord(
      const AIndex: Integer; const AFailure: TGetResult): TGetResult;
    function CountVisible(const AUpTo: Integer): Integer;
    function VisibleIndexAt(const APosition: Integer): Integer;
    procedure SetPredicate(const AValue: TTPredicate<T>);
    procedure SortEntities;
    procedure KeepSortedAt(const AEntity: T);
    procedure SetComparison(const AValue: TComparison<T>);
    procedure OpenEntities;
    procedure OpenDetailEntities;
    procedure CloseEntities;
    procedure SetDetailKey(const AEntity: T);
    procedure ReopenDetail;
    function GetMasterEntity: T;
    function DetailListOf(const AMember: TObject): TObject;
    function FindDetailColumn(
      const AEntity: T; const AList: TObject): TTDetailColumnMap;
    function ReadMasterKey(
      const AEntity: T; const AColumnName: String): TTPrimaryKey;
    function DetailSourceOf<D: class>(
      const AGetter: TTDatasetDetailGetter<T, D>): TTDatasetDetailSource<D>;
    procedure Reload;
    function FindColumnMap(const AField: TField): TTColumnMap;
    function FindColumnMapByName(const AColumnName: String): TTColumnMap;
    procedure AddFieldDef(const AColumnMetadata: TTColumnMetadata);
    procedure AddPropertyFieldDefs;
    procedure AddPropertyFieldDef(const AProperty: TRttiProperty);
    function IsDatasetField(const AProperty: TRttiProperty): Boolean;
    function PropertyFieldType(const AType: TRttiType): TFieldType;
    function SimpleFieldType(const ATypeInfo: PTypeInfo): TFieldType;
    function KindFieldType(const AKind: TTypeKind): TFieldType;

    procedure BuildFieldColumnMap;
    procedure SetReadOnlyFields;
    procedure SetReadOnlyField(const AColumnMap: TTColumnMap);
    procedure SetReadOnlyPropertyFields;

    procedure CopyEntityValues(const ASource: T; const ADest: T);

    function GetLazyID(
      const AColumnMap: TTColumnMap; const AEntity: TObject): TTPrimaryKey;
    procedure SetLazyID(
      const AColumnMap: TTColumnMap;
      const AEntity: TObject;
      const AID: TTPrimaryKey);

    procedure WriteAnsiStringToBuffer(
      const AValue: String;
      const AField: TField;
      var ABuffer: TValueBuffer);
    procedure WriteWideStringToBuffer(
      const AValue: String;
      const AField: TField;
      var ABuffer: TValueBuffer);
    function WriteValueToBuffer(
      const AValue: TValue;
      const AField: TField;
      var ABuffer: TValueBuffer): Boolean;
    function ReadEntityField(
      const AEntity: T;
      const AField: TField;
      var ABuffer: TValueBuffer): Boolean;
    function WriteLazyIDToBuffer(
      const AColumnMap: TTColumnMap;
      const AEntity: T;
      var ABuffer: TValueBuffer): Boolean;
    function WriteMemberValue(
      const AValue: TValue;
      const AField: TField;
      var ABuffer: TValueBuffer): Boolean;

    procedure SetEntityFieldValue(
      const AField: TField;
      const AColumnMap: TTColumnMap;
      const ABuffer: TValueBuffer);
    procedure SetNullEntityFieldValue(const AColumnMap: TTColumnMap);
    procedure SetNullableEntityFieldValue(
      const AField: TField;
      const AColumnMap: TTColumnMap;
      const ABuffer: TValueBuffer);
    procedure SetSimpleEntityFieldValue(
      const AField: TField;
      const AColumnMap: TTColumnMap;
      const ABuffer: TValueBuffer);

    function ReadStringFromBuffer(
      const AField: TField;
      const ABuffer: TValueBuffer): String;

    procedure WriteFloatToBuffer(
      const AValue: TValue;
      const AField: TField;
      var ABuffer: TValueBuffer);
    function ReadFloatFromBuffer(
      const AField: TField;
      const ABuffer: TValueBuffer): Double;

    procedure WriteDateTimeToBuffer(
      const AValue: TDateTime;
      const AField: TField;
      var ABuffer: TValueBuffer);
    function ReadDateTimeFromBuffer(
      const AField: TField;
      const ABuffer: TValueBuffer): TDateTime;
  private
    procedure AttachMaster(
      const AMaster: TTCustomDataset;
      const ASource: TFunc<TTDatasetDetailSource<T>>);
  strict protected
    procedure InternalOpen; override;
    procedure InternalClose; override;
    function IsCursorOpen: Boolean; override;
    procedure InternalInitFieldDefs; override;
    procedure InternalHandleException; override;

    function AllocRecordBuffer: TRecordBuffer; override;
    procedure FreeRecordBuffer(var Buffer: TRecordBuffer); override;
    function GetRecordSize: Word; override;
    procedure InitRecord(Buffer: TRecBuf); override;
    procedure InternalInitRecord(Buffer: TRecBuf); override;

    procedure InternalFirst; override;
    procedure InternalLast; override;
    function GetRecord(Buffer: TRecBuf; GetMode: TGetMode;
      DoCheck: Boolean): TGetResult; override;
    function GetRecordCount: Integer; override;
    function GetRecNo: Integer; override;
    procedure SetRecNo(Value: Integer); override;

    procedure InternalGotoBookmark(Bookmark: TBookmark); override;
    procedure InternalSetToRecord(Buffer: TRecBuf); override;
    function GetBookmarkFlag(Buffer: TRecBuf): TBookmarkFlag; override;
    procedure SetBookmarkFlag(
      Buffer: TRecBuf; Value: TBookmarkFlag); override;
    procedure GetBookmarkData(
      Buffer: TRecBuf; Data: TBookmark); override;
    procedure SetBookmarkData(
      Buffer: TRecBuf; Data: TBookmark); override;
    procedure SetFieldData(Field: TField;
      Buffer: TValueBuffer); override;

    procedure InternalEdit; override;
    procedure InternalInsert; override;
    procedure InternalPost; override;
    procedure InternalCancel; override;
    procedure InternalDelete; override;
  protected
    procedure MasterActiveChanged; override;
    procedure MasterCheckBrowseMode; override;
    procedure MasterRecordChanged; override;
    procedure ApplyDetailChanges; override;
    procedure DetachMaster; override;
  public
    constructor Create(const AContext: TTContext); reintroduce; overload;
    constructor Create(
      const AContext: TTContext;
      const AFilter: TTFilter); reintroduce; overload;
    destructor Destroy; override;

    procedure ApplyUpdates;
    procedure CancelUpdates;
    function CreateDetail<D: class>(
      const AGetter: TTDatasetDetailGetter<T, D>): TTDataset<D>;

    function BookmarkValid(Bookmark: TBookmark): Boolean; override;
    function GetFieldData(Field: TField;
      var Buffer: TValueBuffer): Boolean; override;
    function CreateBlobStream(
      Field: TField; Mode: TBlobStreamMode): TStream; override;
    function Locate(
      const KeyFields: string;
      const KeyValues: Variant;
      Options: TLocateOptions): Boolean; override;
    function Lookup(
      const KeyFields: string;
      const KeyValues: Variant;
      const ResultFields: string): Variant; override;

    property Predicate: TTPredicate<T> read FPredicate write SetPredicate;
    property Comparison: TComparison<T>
      read FComparison write SetComparison;
  end;

resourcestring
  SDatasetNoSession = 'Dataset: session not active.';
  SDatasetNotEditing = 'Dataset: not in edit or insert mode.';
  SDatasetInvalidRecord = 'Dataset: invalid record position.';
  SDatasetNotDetailList =
    'Dataset: the list is not the list of a detail column of %s.';
  SDatasetFieldType =
    'Dataset: the property %s.%s has a type a field cannot show.';
  SDatasetFieldName =
    'Dataset: the property %s.%s has the name of a field already there.';

implementation

{ TTDatasetBlobStream }

constructor TTDatasetBlobStream.Create(
  const AField: TField;
  const AColumnMap: TTColumnMap;
  const AEntity: TObject;
  const AMode: TBlobStreamMode);
begin
  inherited Create;
  FField := AField;
  FColumnMap := AColumnMap;
  FEntity := AEntity;
  FMode := AMode;
  FModified := AMode = bmWrite;

  if AMode <> bmWrite then
    LoadFromEntity;
end;

destructor TTDatasetBlobStream.Destroy;
begin
  if FModified and (FMode in [bmWrite, bmReadWrite]) then
    SaveToEntity;
  inherited Destroy;
end;

procedure TTDatasetBlobStream.WriteBytes(const ABytes: TBytes);
begin
  if Length(ABytes) > 0 then
    inherited Write(ABytes[0], Length(ABytes));
end;

procedure TTDatasetBlobStream.SetStringValue(const AValue: String);
var
  LValue: TValue;
begin
  if FColumnMap.Member.IsNullable and AValue.IsEmpty then
    TValue.Make(nil, FColumnMap.Member.RttiType.Handle, LValue)
  else if FColumnMap.Member.IsNullable then
  begin
    var LNullable := TTNullable<String>.Create(AValue);
    TValue.Make(@LNullable, FColumnMap.Member.RttiType.Handle, LValue);
  end
  else
    LValue := TValue.From<String>(AValue);
  FColumnMap.Member.SetValue(FEntity, LValue);
end;

procedure TTDatasetBlobStream.LoadFromEntity;
var
  LValue: TValue;
  LMethod: TRttiMethod;
  LIsNull: Boolean;
begin
  LValue := FColumnMap.Member.GetValue(FEntity);
  LIsNull := False;

  if LValue.IsNullable then
  begin
    LIsNull := LValue.IsNull;
    if not LIsNull then
    begin
      LMethod := TTValueOrDefaultCache.Instance.GetValueOrDefault(
        LValue.TypeInfo);
      LValue := LMethod.Invoke(LValue, []);
    end;
  end;

  if (not LIsNull) and (not LValue.IsEmpty) then
  begin
    case FField.DataType of
      ftMemo, ftString, ftFixedChar:
        WriteBytes(TEncoding.ANSI.GetBytes(LValue.AsString));

      ftWideMemo, ftWideString, ftFixedWideChar:
        WriteBytes(TEncoding.Unicode.GetBytes(LValue.AsString));

      ftBlob:
        WriteBytes(LValue.AsType<TBytes>());
    end;

    Position := 0;
  end;
end;

procedure TTDatasetBlobStream.SaveToEntity;
var
  LBytes: TBytes;
  LValue: TValue;
begin
  Position := 0;
  SetLength(LBytes, Size);
  if Size > 0 then
    inherited Read(LBytes[0], Size);

  case FField.DataType of
    ftMemo, ftString, ftFixedChar:
      SetStringValue(TEncoding.ANSI.GetString(LBytes));

    ftWideMemo, ftWideString, ftFixedWideChar:
      SetStringValue(TEncoding.Unicode.GetString(LBytes));

    ftBlob:
    begin
      if FColumnMap.Member.IsNullable then
      begin
        var LNullable := TTNullable<TBytes>.Create(LBytes);
        TValue.Make(
          @LNullable, FColumnMap.Member.RttiType.Handle, LValue);
      end
      else
        LValue := TValue.From<TBytes>(LBytes);
      FColumnMap.Member.SetValue(FEntity, LValue);
    end;
  end;
end;

function TTDatasetBlobStream.Write(
  const Buffer; Count: Longint): Longint;
begin
  result := inherited Write(Buffer, Count);
  FModified := True;
end;

{ TTDatasetMasterLink }

constructor TTDatasetMasterLink.Create(const ADetail: TTCustomDataset);
begin
  inherited Create;
  FDetail := ADetail;
end;

procedure TTDatasetMasterLink.ActiveChanged;
begin
  FDetail.MasterActiveChanged;
end;

procedure TTDatasetMasterLink.CheckBrowseMode;
begin
  FDetail.MasterCheckBrowseMode;
end;

procedure TTDatasetMasterLink.RecordChanged(Field: TField);
begin
  if not Assigned(Field) then
    FDetail.MasterRecordChanged;
end;

{ TTCustomDataset }

constructor TTCustomDataset.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDetails := TList<TTCustomDataset>.Create;
end;

destructor TTCustomDataset.Destroy;
var
  LIndex: Integer;
begin
  for LIndex := FDetails.Count - 1 downto 0 do
    FDetails[LIndex].DetachMaster;
  FDetails.Free;
  inherited Destroy;
end;

procedure TTCustomDataset.AddDetail(const ADetail: TTCustomDataset);
begin
  FDetails.Add(ADetail);
end;

procedure TTCustomDataset.RemoveDetail(const ADetail: TTCustomDataset);
var
  LIndex: Integer;
begin
  for LIndex := FDetails.Count - 1 downto 0 do
    if FDetails[LIndex] = ADetail then
      FDetails.Delete(LIndex);
end;

function TTCustomDataset.HasDetails: Boolean;
begin
  result := FDetails.Count > 0;
end;

procedure TTCustomDataset.CheckDetailsBrowseMode;
var
  LDetail: TTCustomDataset;
begin
  for LDetail in FDetails do
    if LDetail.Active then
      LDetail.CheckBrowseMode;
end;

procedure TTCustomDataset.ApplyDetailsChanges;
var
  LDetail: TTCustomDataset;
begin
  for LDetail in FDetails do
    LDetail.ApplyDetailChanges;
end;

{ TTDatasetDetailSource<T> }

constructor TTDatasetDetailSource<T>.Create(
  const AList: TTList<T>;
  const AColumnName: String;
  const AMasterKey: TTPrimaryKey);
begin
  FList := AList;
  FColumnName := AColumnName;
  FMasterKey := AMasterKey;
end;

{ TTDataset<T> }

constructor TTDataset<T>.Create(const AContext: TTContext);
begin
  Create(AContext, TTFilter.Empty());
end;

constructor TTDataset<T>.Create(
  const AContext: TTContext; const AFilter: TTFilter);
begin
  inherited Create(nil);
  FContext := AContext;
  FFilter := AFilter;
  FEntities := nil;
  FSession := nil;
  FEditingEntity := nil;
  FEditingIndex := -1;
  FIsOpen := False;
  FRecordIndex := -1;
  FScanIndex := -1;
  FPredicate := nil;
  FComparison := nil;
  FOwnsEntities := False;
  FIsDetail := False;
  FMaster := nil;
  FMasterSource := nil;
  FMasterLink := nil;
  FDetailSource := nil;
  FCurrentList := nil;
  FDetailColumnName := String.Empty;
  FMasterKey := 0;
  FReopen := False;
  FFieldColumnMap := TDictionary<String, TTColumnMap>.Create;
  FRttiContext := TRttiContext.Create;
  FPropertyFields := TDictionary<String, TRttiProperty>.Create;
end;

destructor TTDataset<T>.Destroy;
begin
  Close;
  if Assigned(FMaster) then
    FMaster.RemoveDetail(Self);
  if Assigned(FMasterLink) then
    FMasterLink.Free;
  if Assigned(FMasterSource) then
    FMasterSource.Free;
  FPropertyFields.Free;
  FFieldColumnMap.Free;
  inherited Destroy;
end;

function TTDataset<T>.GetRecInfo(ABuffer: TRecBuf): PTTDatasetRecInfo;
begin
  result := PTTDatasetRecInfo(ABuffer);
end;

function TTDataset<T>.IsEditingRecord(
  const ARecInfo: PTTDatasetRecInfo): Boolean;
begin
  if (State in [dsEdit, dsInsert]) and Assigned(FEditingEntity) then
  begin
    if FEditingIndex >= 0 then
      result :=
        (ARecInfo^.BookmarkFlag = bfCurrent) and
        (ARecInfo^.RecordIndex = FEditingIndex)
    else
      result := ARecInfo^.BookmarkFlag <> bfCurrent;
  end
  else
    result := False;
end;

function TTDataset<T>.GetActiveEntity: T;
var
  LRecInfo: PTTDatasetRecInfo;
  LIndex: Integer;
begin
  result := nil;

  if State = dsFilter then
  begin
    if (FScanIndex >= 0) and (FScanIndex < FSession.Entities.Count) then
      result := FSession.Entities[FScanIndex];
  end
  else if ActiveBuffer <> 0 then
  begin
    LRecInfo := GetRecInfo(ActiveBuffer);
    LIndex := LRecInfo^.RecordIndex;
    if IsEditingRecord(LRecInfo) then
      result := FEditingEntity
    else if (LIndex >= 0) and (LIndex < FSession.Entities.Count) then
      result := FSession.Entities[LIndex];
  end;
end;

function TTDataset<T>.FindColumnMap(const AField: TField): TTColumnMap;
begin
  if not FFieldColumnMap.TryGetValue(AField.FieldName.ToLowerInvariant, result) then
    result := nil;
end;

function TTDataset<T>.FindColumnMapByName(
  const AColumnName: String): TTColumnMap;
var
  LColumnMap: TTColumnMap;
begin
  result := nil;
  for LColumnMap in FTableMap.Columns do
    if SameText(LColumnMap.Name, AColumnName) then
      result := LColumnMap;
end;

procedure TTDataset<T>.AddFieldDef(const AColumnMetadata: TTColumnMetadata);
const
  GuidSize = 38;
var
  LColumnMap: TTColumnMap;
begin
  LColumnMap := FindColumnMapByName(AColumnMetadata.ColumnName);
  if Assigned(LColumnMap) and LColumnMap.IsCurrency then
    FieldDefs.Add(AColumnMetadata.ColumnName, ftCurrency, 0)
  else if Assigned(LColumnMap) and LColumnMap.IsGuid then
    FieldDefs.Add(AColumnMetadata.ColumnName, ftGuid, GuidSize)
  else
    FieldDefs.Add(
      AColumnMetadata.ColumnName,
      AColumnMetadata.DataType,
      AColumnMetadata.DataSize);
end;

procedure TTDataset<T>.AddPropertyFieldDefs;
var
  LProperty: TRttiProperty;
begin
  FPropertyFields.Clear;
  for LProperty in FRttiContext.GetType(TypeInfo(T)).GetProperties do
    if IsDatasetField(LProperty) then
      AddPropertyFieldDef(LProperty);
end;

function TTDataset<T>.IsDatasetField(const AProperty: TRttiProperty): Boolean;
var
  LAttribute: TCustomAttribute;
begin
  result := False;
  for LAttribute in AProperty.GetAttributes do
    if LAttribute is TDatasetFieldAttribute then
      result := True;
end;

procedure TTDataset<T>.AddPropertyFieldDef(const AProperty: TRttiProperty);
const
  StringFieldSize = 255;
var
  LFieldType: TFieldType;
begin
  if FieldDefs.IndexOf(AProperty.Name) >= 0 then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SDatasetFieldName), [
        AProperty.Parent.Name, AProperty.Name]);
  LFieldType := PropertyFieldType(AProperty.PropertyType);
  if LFieldType = ftUnknown then
    raise ETException.CreateFmt(
      TTLanguage.Instance.Translate(SDatasetFieldType), [
        AProperty.Parent.Name, AProperty.Name]);
  if LFieldType = ftWideString then
    FieldDefs.Add(AProperty.Name, LFieldType, StringFieldSize)
  else
    FieldDefs.Add(AProperty.Name, LFieldType, 0);
  FPropertyFields.Add(AProperty.Name.ToLowerInvariant, AProperty);
end;

function TTDataset<T>.PropertyFieldType(const AType: TRttiType): TFieldType;
var
  LValueField: TRttiField;
begin
  result := ftUnknown;
  if AType.Name.StartsWith('TTNullable<') then
  begin
    LValueField := AType.GetField('FValue');
    if Assigned(LValueField) then
      result := SimpleFieldType(LValueField.FieldType.Handle);
  end
  else
    result := SimpleFieldType(AType.Handle);
end;

function TTDataset<T>.SimpleFieldType(const ATypeInfo: PTypeInfo): TFieldType;
begin
  if ATypeInfo = TypeInfo(Currency) then
    result := ftCurrency
  else if ATypeInfo = TypeInfo(TDateTime) then
    result := ftDateTime
  else if ATypeInfo = TypeInfo(TDate) then
    result := ftDate
  else if ATypeInfo = TypeInfo(TTime) then
    result := ftTime
  else if ATypeInfo = TypeInfo(Boolean) then
    result := ftBoolean
  else
    result := KindFieldType(ATypeInfo^.Kind);
end;

function TTDataset<T>.KindFieldType(const AKind: TTypeKind): TFieldType;
begin
  case AKind of
    tkInteger:
      result := ftInteger;
    tkInt64:
      result := ftLargeint;
    tkFloat:
      result := ftFloat;
    tkString, tkLString, tkWString, tkUString:
      result := ftWideString;
  else
    result := ftUnknown;
  end;
end;

procedure TTDataset<T>.BuildFieldColumnMap;
var
  LColumnMap: TTColumnMap;
begin
  FFieldColumnMap.Clear;
  for LColumnMap in FTableMap.Columns do
    FFieldColumnMap.AddOrSetValue(LColumnMap.Name.ToLowerInvariant, LColumnMap);
end;

procedure TTDataset<T>.SetReadOnlyField(const AColumnMap: TTColumnMap);
var
  LField: TField;
begin
  if Assigned(AColumnMap) then
  begin
    LField := FindField(AColumnMap.Name);
    if Assigned(LField) then
      LField.ReadOnly := True;
  end;
end;

procedure TTDataset<T>.SetReadOnlyFields;
begin
  SetReadOnlyField(FTableMap.PrimaryKey);
  SetReadOnlyField(FTableMap.VersionColumn);

  SetReadOnlyField(FTableMap.Columns.CreatedChangeTracking.ChangedAt);
  SetReadOnlyField(FTableMap.Columns.CreatedChangeTracking.ChangedBy);
  SetReadOnlyField(FTableMap.Columns.UpdatedChangeTracking.ChangedAt);
  SetReadOnlyField(FTableMap.Columns.UpdatedChangeTracking.ChangedBy);
  SetReadOnlyField(FTableMap.Columns.DeletedChangeTracking.ChangedAt);
  SetReadOnlyField(FTableMap.Columns.DeletedChangeTracking.ChangedBy);
  SetReadOnlyPropertyFields;
end;

procedure TTDataset<T>.SetReadOnlyPropertyFields;
var
  LName: String;
  LField: TField;
begin
  for LName in FPropertyFields.Keys do
  begin
    LField := FindField(LName);
    if Assigned(LField) then
      LField.ReadOnly := True;
  end;
end;

procedure TTDataset<T>.CopyEntityValues(const ASource: T; const ADest: T);
var
  LColumnMap: TTColumnMap;
begin
  for LColumnMap in FTableMap.Columns do
  begin
    if LColumnMap.Member.IsClass then
      LColumnMap.Member.CloneLazyID(ADest, ASource)
    else
      LColumnMap.Member.SetValue(
        ADest, LColumnMap.Member.GetValue(ASource));
  end;
end;

function TTDataset<T>.GetLazyID(
  const AColumnMap: TTColumnMap;
  const AEntity: TObject): TTPrimaryKey;
var
  LValue: TValue;
  LObject: TObject;
  LLazy: TTRttiLazy;
begin
  result := 0;
  LValue := AColumnMap.Member.GetValue(AEntity);
  if LValue.IsType<TObject>() then
  begin
    LObject := LValue.AsType<TObject>();
    if Assigned(LObject) then
    begin
      LLazy := TTRttiLazy.Create(LObject);
      try
        result := LLazy.ID;
      finally
        LLazy.Free;
      end;
    end;
  end;
end;

procedure TTDataset<T>.SetLazyID(
  const AColumnMap: TTColumnMap;
  const AEntity: TObject;
  const AID: TTPrimaryKey);
var
  LValue: TValue;
  LObject: TObject;
  LLazy: TTRttiLazy;
begin
  LValue := AColumnMap.Member.GetValue(AEntity);
  if LValue.IsType<TObject>() then
  begin
    LObject := LValue.AsType<TObject>();
    if Assigned(LObject) then
    begin
      LLazy := TTRttiLazy.Create(LObject);
      try
        LLazy.ID := AID;
      finally
        LLazy.Free;
      end;
    end;
  end;
end;

procedure TTDataset<T>.WriteAnsiStringToBuffer(
  const AValue: String;
  const AField: TField;
  var ABuffer: TValueBuffer);
var
  LAnsi: AnsiString;
  LLen: Integer;
begin
  LAnsi := AnsiString(AValue);
  LLen := Length(LAnsi);
  if LLen > AField.Size then
    LLen := AField.Size;
  if LLen > 0 then
    Move(PAnsiChar(LAnsi)^, ABuffer[0], LLen);
  ABuffer[LLen] := 0;
end;

procedure TTDataset<T>.WriteWideStringToBuffer(
  const AValue: String;
  const AField: TField;
  var ABuffer: TValueBuffer);
var
  LLen: Integer;
begin
  LLen := Length(AValue);
  if LLen > AField.Size then
    LLen := AField.Size;
  if LLen > 0 then
    Move(PChar(AValue)^, ABuffer[0], LLen * SizeOf(Char));
  PWord(@ABuffer[LLen * SizeOf(Char)])^ := 0;
end;

function TTDataset<T>.WriteValueToBuffer(
  const AValue: TValue;
  const AField: TField;
  var ABuffer: TValueBuffer): Boolean;
var
  LInt: Integer;
  LInt64: Int64;
  LBool: WordBool;
begin
  result := True;

  case AField.DataType of
    ftSmallint, ftInteger, ftAutoInc:
    begin
      LInt := AValue.AsInteger;
      Move(LInt, ABuffer[0], SizeOf(Integer));
    end;

    ftLargeint:
    begin
      LInt64 := AValue.AsInt64;
      Move(LInt64, ABuffer[0], SizeOf(Int64));
    end;

    ftFloat, ftCurrency, ftBCD, ftFMTBcd, ftSingle:
      WriteFloatToBuffer(AValue, AField, ABuffer);

    ftBoolean:
    begin
      LBool := AValue.AsBoolean;
      Move(LBool, ABuffer[0], SizeOf(WordBool));
    end;

    ftDate, ftTime, ftDateTime, ftTimeStamp:
      WriteDateTimeToBuffer(AValue.AsType<TDateTime>(), AField, ABuffer);

    ftString, ftFixedChar:
      WriteAnsiStringToBuffer(AValue.AsString, AField, ABuffer);

    ftWideString, ftFixedWideChar:
      WriteWideStringToBuffer(AValue.AsString, AField, ABuffer);

    ftGuid:
      WriteAnsiStringToBuffer(
        AValue.AsType<TGUID>().ToString(), AField, ABuffer);
  else
    result := False;
  end;
end;

function TTDataset<T>.ReadStringFromBuffer(
  const AField: TField;
  const ABuffer: TValueBuffer): String;
var
  LAnsi: AnsiString;
  LLen: Integer;
begin
  result := String.Empty;
  case AField.DataType of
    ftString, ftFixedChar, ftGuid:
    begin
      LLen := 0;
      while (LLen < Length(ABuffer)) and (ABuffer[LLen] <> 0) do
        Inc(LLen);
      SetLength(LAnsi, LLen);
      if LLen > 0 then
        Move(ABuffer[0], PAnsiChar(LAnsi)^, LLen);
      result := String(LAnsi);
    end;

    ftWideString, ftFixedWideChar:
      result := String(PChar(@ABuffer[0]));
  end;
end;

procedure TTDataset<T>.WriteFloatToBuffer(
  const AValue: TValue;
  const AField: TField;
  var ABuffer: TValueBuffer);
var
  LDouble: Double;
  LSingle: Single;
  LBcd: TBcd;
begin
  case AField.DataType of
    ftSingle:
    begin
      LSingle := AValue.AsExtended;
      Move(LSingle, ABuffer[0], SizeOf(Single));
    end;

    ftBCD, ftFMTBcd:
    begin
      LBcd := DoubleToBcd(AValue.AsExtended);
      Move(LBcd, ABuffer[0], SizeOf(TBcd));
    end;
  else
    LDouble := AValue.AsExtended;
    Move(LDouble, ABuffer[0], SizeOf(Double));
  end;
end;

function TTDataset<T>.ReadFloatFromBuffer(
  const AField: TField;
  const ABuffer: TValueBuffer): Double;
begin
  case AField.DataType of
    ftSingle:
      result := PSingle(@ABuffer[0])^;

    ftBCD, ftFMTBcd:
      result := BcdToDouble(PBcd(@ABuffer[0])^);
  else
    result := PDouble(@ABuffer[0])^;
  end;
end;

procedure TTDataset<T>.WriteDateTimeToBuffer(
  const AValue: TDateTime;
  const AField: TField;
  var ABuffer: TValueBuffer);
var
  LDateTime: TValueBuffer;
  LTimeStamp: TSQLTimeStamp;
begin
  if AField.DataType = ftTimeStamp then
  begin
    LTimeStamp := DateTimeToSQLTimeStamp(AValue);
    Move(LTimeStamp, ABuffer[0], SizeOf(TSQLTimeStamp));
  end
  else
  begin
    SetLength(LDateTime, SizeOf(TDateTime));
    Move(AValue, LDateTime[0], SizeOf(TDateTime));
    DataConvert(AField, LDateTime, ABuffer, True);
  end;
end;

function TTDataset<T>.ReadDateTimeFromBuffer(
  const AField: TField;
  const ABuffer: TValueBuffer): TDateTime;
var
  LDateTime: TValueBuffer;
begin
  if AField.DataType = ftTimeStamp then
    result := SQLTimeStampToDateTime(PSQLTimeStamp(@ABuffer[0])^)
  else
  begin
    SetLength(LDateTime, SizeOf(TDateTime));
    DataConvert(AField, ABuffer, LDateTime, False);
    Move(LDateTime[0], result, SizeOf(TDateTime));
  end;
end;

procedure TTDataset<T>.SetSimpleEntityFieldValue(
  const AField: TField;
  const AColumnMap: TTColumnMap;
  const ABuffer: TValueBuffer);
var
  LValue: TValue;
  LStr: String;
  LHandled: Boolean;
begin
  LHandled := True;

  case AField.DataType of
    ftSmallint, ftInteger, ftAutoInc:
      LValue := TValue.From<Integer>(PInteger(@ABuffer[0])^);

    ftLargeint:
      LValue := TValue.From<Int64>(PInt64(@ABuffer[0])^);

    ftFloat, ftCurrency, ftBCD, ftFMTBcd, ftSingle:
      if AColumnMap.IsCurrency then
        LValue := TValue.From<Currency>(
          ReadFloatFromBuffer(AField, ABuffer))
      else
        LValue := TValue.From<Double>(ReadFloatFromBuffer(AField, ABuffer));

    ftBoolean:
      LValue := TValue.From<Boolean>(Boolean(PWordBool(@ABuffer[0])^));

    ftDate, ftTime, ftDateTime, ftTimeStamp:
      LValue := TValue.From<TDateTime>(
        ReadDateTimeFromBuffer(AField, ABuffer));

    ftString, ftFixedChar, ftWideString, ftFixedWideChar:
    begin
      LStr := ReadStringFromBuffer(AField, ABuffer);
      LValue := TValue.From<String>(LStr);
    end;

    ftGuid:
    begin
      LStr := ReadStringFromBuffer(AField, ABuffer);
      LValue := TValue.From<TGUID>(TGUID.Create(LStr));
    end;
  else
    LHandled := False;
  end;

  if LHandled then
    AColumnMap.Member.SetValue(FEditingEntity, LValue);
end;

procedure TTDataset<T>.SetNullEntityFieldValue(
  const AColumnMap: TTColumnMap);
var
  LBuffer: TBytes;
  LValue: TValue;
begin
  SetLength(LBuffer, AColumnMap.Member.RttiType.TypeSize);
  FillChar(LBuffer[0], Length(LBuffer), 0);
  TValue.Make(@LBuffer[0], AColumnMap.Member.RttiType.Handle, LValue);
  AColumnMap.Member.SetValue(FEditingEntity, LValue);
end;

procedure TTDataset<T>.SetNullableEntityFieldValue(
  const AField: TField;
  const AColumnMap: TTColumnMap;
  const ABuffer: TValueBuffer);
var
  LValue: TValue;
  LStr: String;
  LHandled: Boolean;
begin
  LHandled := True;

  case AField.DataType of
    ftSmallint, ftInteger, ftAutoInc:
    begin
      var LNullable := TTNullable<Integer>.Create(
        PInteger(@ABuffer[0])^);
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;

    ftLargeint:
    begin
      var LNullable := TTNullable<Int64>.Create(
        PInt64(@ABuffer[0])^);
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;

    ftFloat, ftCurrency, ftBCD, ftFMTBcd, ftSingle:
    begin
      if AColumnMap.IsCurrency then
      begin
        var LCurrency := TTNullable<Currency>.Create(
          ReadFloatFromBuffer(AField, ABuffer));
        TValue.Make(
          @LCurrency, AColumnMap.Member.RttiType.Handle, LValue);
      end
      else
      begin
        var LNullable := TTNullable<Double>.Create(
          ReadFloatFromBuffer(AField, ABuffer));
        TValue.Make(
          @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
      end;
    end;

    ftBoolean:
    begin
      var LNullable := TTNullable<Boolean>.Create(
        Boolean(PWordBool(@ABuffer[0])^));
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;

    ftDate, ftTime, ftDateTime, ftTimeStamp:
    begin
      var LNullable := TTNullable<TDateTime>.Create(
        ReadDateTimeFromBuffer(AField, ABuffer));
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;

    ftString, ftFixedChar, ftWideString, ftFixedWideChar:
    begin
      LStr := ReadStringFromBuffer(AField, ABuffer);
      var LNullable := TTNullable<String>.Create(LStr);
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;

    ftGuid:
    begin
      LStr := ReadStringFromBuffer(AField, ABuffer);
      var LNullable := TTNullable<TGUID>.Create(TGUID.Create(LStr));
      TValue.Make(
        @LNullable, AColumnMap.Member.RttiType.Handle, LValue);
    end;
  else
    LHandled := False;
  end;

  if LHandled then
    AColumnMap.Member.SetValue(FEditingEntity, LValue);
end;

procedure TTDataset<T>.SetEntityFieldValue(
  const AField: TField;
  const AColumnMap: TTColumnMap;
  const ABuffer: TValueBuffer);
begin
  if AColumnMap.Member.IsClass then
  begin
    if Length(ABuffer) >= SizeOf(TTPrimaryKey) then
      SetLazyID(AColumnMap, FEditingEntity, PInteger(@ABuffer[0])^);
  end
  else if Length(ABuffer) = 0 then
  begin
    if AColumnMap.Member.IsNullable then
      SetNullEntityFieldValue(AColumnMap);
  end
  else if AColumnMap.Member.IsNullable then
    SetNullableEntityFieldValue(AField, AColumnMap, ABuffer)
  else
    SetSimpleEntityFieldValue(AField, AColumnMap, ABuffer);
end;

procedure TTDataset<T>.InternalOpen;
begin
  FTableMap := TTMapper.Instance.Load<T>();
  FTableMetadata := FContext.GetMetadata<T>();
  OpenEntities;
  FSession := FContext.CreateSession<T>(FEntities);
  SortEntities;

  InternalInitFieldDefs;
  CreateFields;
  BindFields(True);

  BuildFieldColumnMap;
  SetReadOnlyFields;

  BookmarkSize := SizeOf(Integer);
  FRecordIndex := -1;
  FIsOpen := True;
end;

procedure TTDataset<T>.InternalHandleException;
begin
  if Assigned(ApplicationHandleException) then
    ApplicationHandleException(Self);
end;

procedure TTDataset<T>.FreeEditingEntity;
begin
  if Assigned(FEditingEntity) then
  begin
    if FEditingIndex >= 0 then
      FContext.FreeClone<T>(FEditingEntity)
    else
      FContext.FreeEntity<T>(FEditingEntity);
    FEditingEntity := nil;
    FEditingIndex := -1;
  end;
end;

procedure TTDataset<T>.InternalClose;
begin
  FreeEditingEntity;

  FreeAndNil(FSession);
  CloseEntities;

  BindFields(False);
  DestroyFields;

  FFieldColumnMap.Clear;
  FPropertyFields.Clear;
  FIsOpen := False;
end;

function TTDataset<T>.IsCursorOpen: Boolean;
begin
  result := FIsOpen;
end;

procedure TTDataset<T>.InternalInitFieldDefs;
var
  LColumnMetadata: TTColumnMetadata;
begin
  FieldDefs.Clear;

  if not Assigned(FTableMetadata) then
  begin
    FTableMap := TTMapper.Instance.Load<T>();
    FTableMetadata := FContext.GetMetadata<T>();
  end;

  for LColumnMetadata in FTableMetadata.Columns do
    AddFieldDef(LColumnMetadata);
  AddPropertyFieldDefs;
end;

function TTDataset<T>.GetRecordSize: Word;
begin
  result := SizeOf(TTDatasetRecInfo);
end;

function TTDataset<T>.AllocRecordBuffer: TRecordBuffer;
begin
  result := TRecordBuffer(AllocMem(
    SizeOf(TTDatasetRecInfo) + CalcFieldsSize));
end;

procedure TTDataset<T>.FreeRecordBuffer(var Buffer: TRecordBuffer);
begin
  FreeMem(Pointer(Buffer));
  Buffer := nil;
end;

procedure TTDataset<T>.InitRecord(Buffer: TRecBuf);
begin
  InternalInitRecord(Buffer);
  ClearCalcFields(Buffer);
  SetBookmarkFlag(Buffer, bfInserted);
end;

procedure TTDataset<T>.InternalInitRecord(Buffer: TRecBuf);
begin
  FillChar(Pointer(Buffer)^, SizeOf(TTDatasetRecInfo), 0);
  GetRecInfo(Buffer)^.RecordIndex := -1;
  GetRecInfo(Buffer)^.BookmarkFlag := bfInserted;
end;

procedure TTDataset<T>.InternalFirst;
begin
  FRecordIndex := -1;
end;

procedure TTDataset<T>.InternalLast;
begin
  FRecordIndex := FSession.Entities.Count;
end;

function TTDataset<T>.GetRecord(
  Buffer: TRecBuf; GetMode: TGetMode;
  DoCheck: Boolean): TGetResult;
begin
  result := grOK;

  case GetMode of
    gmNext:
      result := MoveToRecord(NextVisible(FRecordIndex), grEOF);
    gmPrior:
      result := MoveToRecord(PriorVisible(FRecordIndex), grBOF);
    gmCurrent:
      if not IsVisible(FRecordIndex) then
        result := grError;
  end;

  if result = grOK then
  begin
    GetRecInfo(Buffer)^.RecordIndex := FRecordIndex;
    GetRecInfo(Buffer)^.BookmarkFlag := bfCurrent;
    if CalcFieldsSize > 0 then
      GetCalcFields(Buffer);
  end
  else if (result = grError) and DoCheck then
    DatabaseError(TTLanguage.Instance.Translate(SDatasetInvalidRecord));
end;

function TTDataset<T>.GetRecordCount: Integer;
begin
  result := -1;
  if Assigned(FSession) then
    result := CountVisible(FSession.Entities.Count);
end;

function TTDataset<T>.GetRecNo: Integer;
begin
  UpdateCursorPos;
  if IsVisible(FRecordIndex) then
    result := CountVisible(FRecordIndex) + 1
  else
    result := 0;
end;

procedure TTDataset<T>.SetRecNo(Value: Integer);
var
  LIndex: Integer;
begin
  LIndex := VisibleIndexAt(Value - 1);
  if LIndex >= 0 then
  begin
    FRecordIndex := LIndex;
    Resync([]);
  end;
end;

function TTDataset<T>.GetBookmarkFlag(
  Buffer: TRecBuf): TBookmarkFlag;
begin
  result := GetRecInfo(Buffer)^.BookmarkFlag;
end;

procedure TTDataset<T>.SetBookmarkFlag(
  Buffer: TRecBuf; Value: TBookmarkFlag);
begin
  GetRecInfo(Buffer)^.BookmarkFlag := Value;
end;

procedure TTDataset<T>.GetBookmarkData(
  Buffer: TRecBuf; Data: TBookmark);
begin
  if Length(Data) >= SizeOf(Integer) then
    PInteger(@Data[0])^ := GetRecInfo(Buffer)^.RecordIndex;
end;

procedure TTDataset<T>.SetBookmarkData(
  Buffer: TRecBuf; Data: TBookmark);
begin
  if Length(Data) >= SizeOf(Integer) then
    GetRecInfo(Buffer)^.RecordIndex := PInteger(@Data[0])^;
end;

procedure TTDataset<T>.InternalGotoBookmark(Bookmark: TBookmark);
begin
  if Length(Bookmark) >= SizeOf(Integer) then
    FRecordIndex := PInteger(@Bookmark[0])^;
end;

procedure TTDataset<T>.InternalSetToRecord(Buffer: TRecBuf);
begin
  FRecordIndex := GetRecInfo(Buffer)^.RecordIndex;
end;

function TTDataset<T>.BookmarkValid(Bookmark: TBookmark): Boolean;
var
  LIndex: Integer;
begin
  result := Assigned(FSession) and
    (Length(Bookmark) >= SizeOf(Integer));
  if result then
  begin
    LIndex := PInteger(@Bookmark[0])^;
    result := IsVisible(LIndex);
  end;
end;

function TTDataset<T>.GetFieldData(
  Field: TField; var Buffer: TValueBuffer): Boolean;
var
  LEntity: T;
begin
  result := False;

  if (Field.FieldNo >= 1) and
    (not (Field.DataType in [ftBlob, ftMemo, ftWideMemo, ftGraphic,
      ftFmtMemo, ftOraBlob, ftOraClob])) then
  begin
    LEntity := GetActiveEntity;
    if Assigned(LEntity) then
      result := ReadEntityField(LEntity, Field, Buffer);
  end;
end;

function TTDataset<T>.ReadEntityField(
  const AEntity: T;
  const AField: TField;
  var ABuffer: TValueBuffer): Boolean;
var
  LColumnMap: TTColumnMap;
  LProperty: TRttiProperty;
begin
  result := False;
  LColumnMap := FindColumnMap(AField);
  if Assigned(LColumnMap) and LColumnMap.Member.IsClass then
    result := WriteLazyIDToBuffer(LColumnMap, AEntity, ABuffer)
  else if Assigned(LColumnMap) then
    result := WriteMemberValue(
      LColumnMap.Member.GetValue(AEntity), AField, ABuffer)
  else if FPropertyFields.TryGetValue(
    AField.FieldName.ToLowerInvariant, LProperty) then
    result := WriteMemberValue(
      LProperty.GetValue(TObject(AEntity)), AField, ABuffer);
end;

function TTDataset<T>.WriteLazyIDToBuffer(
  const AColumnMap: TTColumnMap;
  const AEntity: T;
  var ABuffer: TValueBuffer): Boolean;
var
  LID: TTPrimaryKey;
begin
  LID := GetLazyID(AColumnMap, AEntity);
  result := LID <> 0;
  if result and (Length(ABuffer) > 0) then
    PInteger(@ABuffer[0])^ := LID;
end;

function TTDataset<T>.WriteMemberValue(
  const AValue: TValue;
  const AField: TField;
  var ABuffer: TValueBuffer): Boolean;
var
  LValue: TValue;
  LMethod: TRttiMethod;
  LIsNull: Boolean;
begin
  result := False;
  LValue := AValue;
  LIsNull := False;
  if LValue.IsNullable then
  begin
    LIsNull := LValue.IsNull;
    if not LIsNull then
    begin
      LMethod := TTValueOrDefaultCache.Instance.GetValueOrDefault(
        LValue.TypeInfo);
      LValue := LMethod.Invoke(LValue, []);
    end;
  end;
  if (not LIsNull) and (Length(ABuffer) = 0) then
    result := True
  else if not LIsNull then
    result := WriteValueToBuffer(LValue, AField, ABuffer);
end;

procedure TTDataset<T>.SetFieldData(
  Field: TField; Buffer: TValueBuffer);
var
  LColumnMap: TTColumnMap;
begin
  if not (State in [dsEdit, dsInsert]) then
    DatabaseError(TTLanguage.Instance.Translate(SDatasetNotEditing));

  if Field.FieldNo >= 1 then
  begin
    LColumnMap := FindColumnMap(Field);
    if Assigned(LColumnMap) then
    begin
      SetEntityFieldValue(Field, LColumnMap, Buffer);
      DataEvent(deFieldChange, IntPtr(Field));
    end;
  end;
end;

procedure TTDataset<T>.InternalEdit;
var
  LEntity: T;
  LRecInfo: PTTDatasetRecInfo;
  LIndex: Integer;
begin
  LRecInfo := GetRecInfo(ActiveBuffer);
  LIndex := LRecInfo^.RecordIndex;
  if (LIndex < 0) or (LIndex >= FSession.Entities.Count) then
    DatabaseError(TTLanguage.Instance.Translate(SDatasetInvalidRecord));
  LEntity := FSession.Entities[LIndex];
  FEditingEntity := FContext.CloneEntity<T>(LEntity);
  FEditingIndex := LIndex;
end;

procedure TTDataset<T>.InternalInsert;
begin
  FEditingEntity := FContext.CreateEntity<T>();
  FEditingIndex := -1;
  SetDetailKey(FEditingEntity);
end;

procedure TTDataset<T>.InternalPost;
var
  LRecInfo: PTTDatasetRecInfo;
  LIndex: Integer;
  LEntity: T;
begin
  if State = dsEdit then
  begin
    LRecInfo := GetRecInfo(ActiveBuffer);
    LIndex := LRecInfo^.RecordIndex;
    LEntity := FSession.Entities[LIndex];
    FContext.Validate<T>(FEditingEntity);
    CopyEntityValues(FEditingEntity, LEntity);
    FSession.Update(LEntity);
    FreeEditingEntity;
    KeepSortedAt(LEntity);
  end
  else if State = dsInsert then
  begin
    LEntity := FEditingEntity;
    FSession.Insert(LEntity);
    FEditingEntity := nil;
    FRecordIndex := FSession.Entities.Count - 1;
    KeepSortedAt(LEntity);
  end;
end;

procedure TTDataset<T>.InternalCancel;
begin
  FreeEditingEntity;
end;

procedure TTDataset<T>.InternalDelete;
var
  LRecInfo: PTTDatasetRecInfo;
  LIndex: Integer;
  LEntity: T;
begin
  LRecInfo := GetRecInfo(ActiveBuffer);
  LIndex := LRecInfo^.RecordIndex;
  if (LIndex < 0) or (LIndex >= FSession.Entities.Count) then
    DatabaseError(TTLanguage.Instance.Translate(SDatasetInvalidRecord));
  LEntity := FSession.Entities[LIndex];
  FSession.Delete(LEntity);
end;

function TTDataset<T>.CreateBlobStream(
  Field: TField; Mode: TBlobStreamMode): TStream;
var
  LEntity: T;
  LColumnMap: TTColumnMap;
begin
  result := nil;

  LEntity := GetActiveEntity;
  if Assigned(LEntity) then
  begin
    LColumnMap := FindColumnMap(Field);
    if Assigned(LColumnMap) then
      result := TTDatasetBlobStream.Create(
        Field, LColumnMap, LEntity, Mode);
  end;

  if not Assigned(result) then
    result := TMemoryStream.Create;
end;

function TTDataset<T>.Locate(
  const KeyFields: string;
  const KeyValues: Variant;
  Options: TLocateOptions): Boolean;
var
  LIndex: Integer;
begin
  CheckBrowseMode;
  LIndex := FindRecordIndex(KeyFields, KeyValues, Options);
  result := LIndex >= 0;
  if result then
    GotoRecordIndex(LIndex);
end;

function TTDataset<T>.Lookup(
  const KeyFields: string;
  const KeyValues: Variant;
  const ResultFields: string): Variant;
var
  LIndex: Integer;
begin
  result := Null;
  LIndex := FindRecordIndex(KeyFields, KeyValues, []);
  if LIndex >= 0 then
    result := ReadRecordValues(LIndex, ResultFields);
end;

procedure TTDataset<T>.ApplyUpdates;
begin
  if not Assigned(FSession) then
    raise ETException.Create(
      TTLanguage.Instance.Translate(SDatasetNoSession));
  CheckBrowseMode;
  if HasDetails then
  begin
    CheckDetailsBrowseMode;
    FContext.RunInTransaction(
      procedure
      begin
        FSession.ApplyChanges;
        ApplyDetailsChanges;
      end);
  end
  else
    FSession.ApplyChanges;
  Reload;
end;

procedure TTDataset<T>.CancelUpdates;
begin
  if Active then
  begin
    Cancel;
    Reload;
  end
  else
    Open;
end;

function TTDataset<T>.GetPrimaryKey(const AEntity: T): TTPrimaryKey;
begin
  result := FTableMap.PrimaryKey.Member.GetValue(
    AEntity).AsType<TTPrimaryKey>();
end;

function TTDataset<T>.GetActivePrimaryKey: TTPrimaryKey;
var
  LEntity: T;
begin
  result := 0;
  LEntity := GetActiveEntity;
  if Assigned(LEntity) then
    result := GetPrimaryKey(LEntity);
end;

function TTDataset<T>.FindEntityIndex(
  const APrimaryKey: TTPrimaryKey): Integer;
var
  LIndex: Integer;
begin
  result := -1;
  LIndex := 0;
  while (result < 0) and (LIndex < FSession.Entities.Count) do
  begin
    if GetPrimaryKey(FSession.Entities[LIndex]) = APrimaryKey then
      result := LIndex;
    Inc(LIndex);
  end;
end;

procedure TTDataset<T>.GotoPrimaryKey(const APrimaryKey: TTPrimaryKey);
var
  LIndex: Integer;
begin
  LIndex := FindEntityIndex(APrimaryKey);
  if IsVisible(LIndex) then
  begin
    FRecordIndex := LIndex;
    Resync([]);
  end;
end;

function TTDataset<T>.FindRecordIndex(
  const AKeyFields: String;
  const AKeyValues: Variant;
  const AOptions: TLocateOptions): Integer;
var
  LFields: TList<TField>;
  LState: TDataSetState;
begin
  result := -1;
  if Active then
  begin
    LFields := TList<TField>.Create;
    try
      GetFieldList(LFields, AKeyFields);
      LState := SetTempState(dsFilter);
      try
        result := ScanRecords(LFields, AKeyValues, AOptions);
      finally
        RestoreState(LState);
      end;
    finally
      LFields.Free;
    end;
  end;
end;

function TTDataset<T>.ScanRecords(
  const AFields: TList<TField>;
  const AKeyValues: Variant;
  const AOptions: TLocateOptions): Integer;
var
  LIndex: Integer;
begin
  result := -1;
  LIndex := 0;
  while (result < 0) and (LIndex < FSession.Entities.Count) do
  begin
    FScanIndex := LIndex;
    if IsVisible(LIndex) and
      MatchesRecord(AFields, AKeyValues, AOptions) then
      result := LIndex;
    Inc(LIndex);
  end;
  FScanIndex := -1;
end;

function TTDataset<T>.MatchesRecord(
  const AFields: TList<TField>;
  const AKeyValues: Variant;
  const AOptions: TLocateOptions): Boolean;
var
  LIndex: Integer;
begin
  if AFields.Count = 1 then
    result := MatchesField(AFields[0], AKeyValues, AOptions)
  else
  begin
    result := True;
    LIndex := 0;
    while result and (LIndex < AFields.Count) do
    begin
      result := MatchesField(AFields[LIndex], AKeyValues[LIndex], AOptions);
      Inc(LIndex);
    end;
  end;
end;

function TTDataset<T>.MatchesField(
  const AField: TField;
  const AKeyValue: Variant;
  const AOptions: TLocateOptions): Boolean;
begin
  if AField.IsNull or VarIsNull(AKeyValue) then
    result := AField.IsNull and VarIsNull(AKeyValue)
  else if AField.DataType in [ftString, ftFixedChar, ftWideString,
    ftFixedWideChar, ftMemo, ftWideMemo] then
    result := MatchesText(AField.AsString, AKeyValue, AOptions)
  else
    result := AField.Value = AKeyValue;
end;

function TTDataset<T>.MatchesText(
  const AText: String;
  const AKeyValue: Variant;
  const AOptions: TLocateOptions): Boolean;
var
  LKey: String;
  LIgnoreCase: Boolean;
begin
  LKey := VarToStr(AKeyValue);
  LIgnoreCase := loCaseInsensitive in AOptions;
  if loPartialKey in AOptions then
    result := AText.StartsWith(LKey, LIgnoreCase)
  else
    result := String.Compare(AText, LKey, LIgnoreCase) = 0;
end;

function TTDataset<T>.ReadRecordValues(
  const AIndex: Integer; const AResultFields: String): Variant;
var
  LState: TDataSetState;
begin
  LState := SetTempState(dsFilter);
  try
    FScanIndex := AIndex;
    result := FieldValues[AResultFields];
  finally
    FScanIndex := -1;
    RestoreState(LState);
  end;
end;

procedure TTDataset<T>.GotoRecordIndex(const AIndex: Integer);
begin
  DoBeforeScroll;
  FRecordIndex := AIndex;
  Resync([rmExact, rmCenter]);
  DoAfterScroll;
end;

function TTDataset<T>.IsVisible(const AIndex: Integer): Boolean;
begin
  result := Assigned(FSession) and
    (AIndex >= 0) and (AIndex < FSession.Entities.Count);
  if result and Assigned(FPredicate) then
    result := FPredicate(FSession.Entities[AIndex]);
end;

function TTDataset<T>.NextVisible(const AIndex: Integer): Integer;
var
  LIndex: Integer;
begin
  result := -1;
  LIndex := AIndex + 1;
  while (result < 0) and (LIndex < FSession.Entities.Count) do
  begin
    if IsVisible(LIndex) then
      result := LIndex;
    Inc(LIndex);
  end;
end;

function TTDataset<T>.PriorVisible(const AIndex: Integer): Integer;
var
  LIndex: Integer;
begin
  result := -1;
  LIndex := AIndex - 1;
  while (result < 0) and (LIndex >= 0) do
  begin
    if IsVisible(LIndex) then
      result := LIndex;
    Dec(LIndex);
  end;
end;

function TTDataset<T>.MoveToRecord(
  const AIndex: Integer; const AFailure: TGetResult): TGetResult;
begin
  if AIndex >= 0 then
  begin
    FRecordIndex := AIndex;
    result := grOK;
  end
  else
    result := AFailure;
end;

function TTDataset<T>.CountVisible(const AUpTo: Integer): Integer;
var
  LIndex: Integer;
begin
  if Assigned(FPredicate) then
  begin
    result := 0;
    for LIndex := 0 to AUpTo - 1 do
      if IsVisible(LIndex) then
        Inc(result);
  end
  else
    result := AUpTo;
end;

function TTDataset<T>.VisibleIndexAt(const APosition: Integer): Integer;
var
  LIndex: Integer;
  LCount: Integer;
begin
  result := -1;
  LIndex := 0;
  LCount := 0;
  while (result < 0) and (LIndex < FSession.Entities.Count) do
  begin
    if IsVisible(LIndex) then
    begin
      if LCount = APosition then
        result := LIndex;
      Inc(LCount);
    end;
    Inc(LIndex);
  end;
end;

procedure TTDataset<T>.SetPredicate(const AValue: TTPredicate<T>);
begin
  if Active then
    CheckBrowseMode;
  FPredicate := AValue;
  if Active then
    First;
end;

procedure TTDataset<T>.SortEntities;
begin
  if Assigned(FComparison) and Assigned(FSession) then
    FSession.Entities.Sort(TComparer<T>.Construct(FComparison));
end;

procedure TTDataset<T>.KeepSortedAt(const AEntity: T);
begin
  if Assigned(FComparison) then
  begin
    SortEntities;
    FRecordIndex := FindEntityIndex(GetPrimaryKey(AEntity));
  end;
end;

procedure TTDataset<T>.SetComparison(const AValue: TComparison<T>);
var
  LPrimaryKey: TTPrimaryKey;
begin
  if Active then
    CheckBrowseMode;
  FComparison := AValue;
  if Active and Assigned(FComparison) then
  begin
    LPrimaryKey := GetActivePrimaryKey;
    SortEntities;
    FRecordIndex := FindEntityIndex(LPrimaryKey);
    Resync([]);
  end;
end;

procedure TTDataset<T>.OpenEntities;
begin
  if FIsDetail then
    OpenDetailEntities
  else
  begin
    FEntities := FContext.CreateEntityList<T>();
    FOwnsEntities := True;
    FContext.Select<T>(FEntities, FFilter);
  end;
end;

procedure TTDataset<T>.OpenDetailEntities;
var
  LSource: TTDatasetDetailSource<T>;
begin
  LSource := TTDatasetDetailSource<T>.Create(nil, String.Empty, 0);
  if Assigned(FMaster) then
    LSource := FDetailSource();
  FCurrentList := LSource.List;
  FDetailColumnName := LSource.ColumnName;
  FMasterKey := LSource.MasterKey;
  FOwnsEntities := not Assigned(FCurrentList);
  if FOwnsEntities then
    FEntities := FContext.CreateEntityList<T>()
  else
    FEntities := FCurrentList;
end;

procedure TTDataset<T>.CloseEntities;
begin
  if FOwnsEntities then
    FreeAndNil(FEntities)
  else
    FEntities := nil;
  FCurrentList := nil;
end;

procedure TTDataset<T>.SetDetailKey(const AEntity: T);
var
  LColumnMap: TTColumnMap;
begin
  if FIsDetail and (FMasterKey <> 0) then
  begin
    LColumnMap := FindColumnMapByName(FDetailColumnName);
    if Assigned(LColumnMap) then
    begin
      if LColumnMap.Member.IsClass then
        SetLazyID(LColumnMap, AEntity, FMasterKey)
      else
        LColumnMap.Member.SetValue(
          AEntity, TValue.From<TTPrimaryKey>(FMasterKey));
    end;
  end;
end;

procedure TTDataset<T>.ReopenDetail;
begin
  FReopen := False;
  Close;
  Open;
end;

function TTDataset<T>.GetMasterEntity: T;
begin
  result := nil;
  if Active and Assigned(FSession) then
  begin
    if (State = dsEdit) and (FEditingIndex >= 0) then
      result := FSession.Entities[FEditingIndex]
    else
      result := GetActiveEntity;
  end;
end;

function TTDataset<T>.DetailListOf(const AMember: TObject): TObject;
var
  LContext: TRttiContext;
  LField: TRttiField;
begin
  result := AMember;
  if Assigned(AMember) and TTRttiLazy.IsLazy(AMember) then
  begin
    LContext := TRttiContext.Create;
    LField := LContext.GetType(AMember.ClassType).GetField('FList');
    if Assigned(LField) then
      result := LField.GetValue(AMember).AsObject;
  end;
end;

function TTDataset<T>.FindDetailColumn(
  const AEntity: T; const AList: TObject): TTDetailColumnMap;
var
  LColumn: TTDetailColumnMap;
begin
  result := nil;
  for LColumn in FTableMap.DetailColumns do
    if Assigned(LColumn.Member) and (DetailListOf(
      LColumn.Member.GetValue(AEntity).AsObject) = AList) then
      result := LColumn;
end;

function TTDataset<T>.ReadMasterKey(
  const AEntity: T; const AColumnName: String): TTPrimaryKey;
var
  LColumnMap: TTColumnMap;
begin
  result := 0;
  LColumnMap := FindColumnMapByName(AColumnName);
  if Assigned(LColumnMap) then
    result := LColumnMap.Member.GetValue(AEntity).AsType<TTPrimaryKey>();
end;

function TTDataset<T>.DetailSourceOf<D>(
  const AGetter: TTDatasetDetailGetter<T, D>): TTDatasetDetailSource<D>;
var
  LEntity: T;
  LList: TTList<D>;
  LColumn: TTDetailColumnMap;
begin
  result := TTDatasetDetailSource<D>.Create(nil, String.Empty, 0);
  LEntity := GetMasterEntity;
  if Assigned(LEntity) then
  begin
    LList := AGetter(LEntity);
    LColumn := FindDetailColumn(LEntity, LList);
    if not Assigned(LColumn) then
      raise ETException.CreateFmt(
        TTLanguage.Instance.Translate(SDatasetNotDetailList), [
          LEntity.ClassName]);
    result := TTDatasetDetailSource<D>.Create(
      LList, LColumn.DetailName, ReadMasterKey(LEntity, LColumn.Name));
  end;
end;

procedure TTDataset<T>.Reload;
var
  LPrimaryKey: TTPrimaryKey;
begin
  LPrimaryKey := GetActivePrimaryKey;
  Close;
  Open;
  GotoPrimaryKey(LPrimaryKey);
end;

procedure TTDataset<T>.AttachMaster(
  const AMaster: TTCustomDataset;
  const ASource: TFunc<TTDatasetDetailSource<T>>);
begin
  FIsDetail := True;
  FMaster := AMaster;
  FDetailSource := ASource;
  FMasterSource := TDataSource.Create(nil);
  FMasterSource.DataSet := AMaster;
  FMasterLink := TTDatasetMasterLink.Create(Self);
  FMasterLink.DataSource := FMasterSource;
  AMaster.AddDetail(Self);
end;

procedure TTDataset<T>.MasterActiveChanged;
begin
  if FMasterLink.Active then
  begin
    if FReopen or Active then
      ReopenDetail;
  end
  else if Active then
  begin
    Close;
    FReopen := True;
  end;
end;

procedure TTDataset<T>.MasterCheckBrowseMode;
begin
  if Active then
    CheckBrowseMode;
end;

procedure TTDataset<T>.MasterRecordChanged;
begin
  if Active and (FDetailSource().List <> FCurrentList) then
    ReopenDetail;
end;

procedure TTDataset<T>.ApplyDetailChanges;
begin
  if Active and Assigned(FSession) then
    FSession.ApplyChanges;
end;

procedure TTDataset<T>.DetachMaster;
begin
  Close;
  FReopen := False;
  FMasterLink.DataSource := nil;
  FMaster := nil;
  FDetailSource := nil;
end;

function TTDataset<T>.CreateDetail<D>(
  const AGetter: TTDatasetDetailGetter<T, D>): TTDataset<D>;
begin
  result := TTDataset<D>.Create(FContext);
  try
    result.AttachMaster(
      Self,
      function: TTDatasetDetailSource<D>
      begin
        result := DetailSourceOf<D>(AGetter);
      end);
  except
    result.Free;
    raise;
  end;
end;

end.
