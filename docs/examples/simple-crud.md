---
title: Simple CRUD (SQLite)
---

# Simple CRUD (SQLite)

A complete walkthrough of the **Simple.SQLite** demo application. This is a VCL desktop app that demonstrates basic CRUD operations with SQLite.

## Project Structure

```
Demos/Simple.SQLite/
  Demo.dpr                - Main project file
  Demo.Model.pas          - Entity definition
  Demo.MainForm.pas       - Main form with CRUD
  Demo.EditDialog.pas     - Insert/Edit dialog
  Demo.DatabaseBuilder.pas - Schema creation
```

## Entity Definition

The entity class maps to a `MasterData` table. Each field is decorated with Trysil attributes for column mapping and validation.

```pascal
unit Demo.Model;

{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

interface

uses
  System.Classes,
  System.SysUtils,
  Trysil.Types,
  Trysil.Attributes,
  Trysil.Validation.Attributes;

type
  [TTable('MasterData')]
  [TSequence('MasterData')]
  TTMasterData = class
  strict private
    [TPrimaryKey]
    [TColumn('ID')]
    FID: TTPrimaryKey;

    [TRequired]
    [TMaxLength(30)]
    [TColumn('Firstname')]
    FFirstname: String;

    [TRequired]
    [TMaxLength(30)]
    [TColumn('Lastname')]
    FLastname: String;

    [TMaxLength(50)]
    [TColumn('Company')]
    FCompany: String;

    [TMaxLength(255)]
    [TEmail]
    [TColumn('Email')]
    FEmail: String;

    [TMaxLength(20)]
    [TColumn('Phone')]
    FPhone: String;

    [TColumn('VersionID')]
    [TVersionColumn]
    FVersionID: TTVersion;
  public
    function ToString(): String; override;

    property ID: TTPrimaryKey read FID;
    property Firstname: String read FFirstname write FFirstname;
    property Lastname: String read FLastname write FLastname;
    property Company: String read FCompany write FCompany;
    property Email: String read FEmail write FEmail;
    property Phone: String read FPhone write FPhone;
    property VersionID: TTVersion read FVersionID;
  end;
```

Key points:

- `[TRequired]` on `Firstname` and `Lastname` -- validation will reject empty values.
- `[TMaxLength]` enforces string length limits.
- `[TEmail]` validates email format on the `Email` field.
- `[TVersionColumn]` enables optimistic locking -- updates will fail if another user has modified the record in the meantime.
- `ID` and `VersionID` are read-only properties: Trysil manages them via RTTI on the underlying `strict private` fields.

## Setting Up the Connection

The form constructor creates a SQLite connection, a `TTContext`, and the in-memory list that will hold loaded entities.

```pascal
constructor TMainForm.Create(AOwner: TComponent);
const
  DatabaseName: String = 'Test.db';
begin
  inherited Create(AOwner);
  // Disable pooling for single-user desktop app
  TTFireDACConnectionPool.Instance.Config.Enabled := False;

  FCreateDatabase := not TFile.Exists(DatabaseName);

  // Register and create SQLite connection
  TTSQLiteConnection.RegisterConnection('Test', DatabaseName);
  FConnection := TTSQLiteConnection.Create('Test');
  FContext := TTContext.Create(FConnection);

  FMasterData := FContext.CreateEntityList<TTMasterData>();
end;
```

Connection pooling is turned off because this is a single-user desktop application holding one connection for its whole life: there is nothing for a pool to hand out, and leaving it on would keep the database file open past the point where the connection is freed. A server application leaves it enabled, which is the default.

## Auto-Creating the Database

If the database file does not exist, the app creates the schema automatically on startup. The SQL script is embedded in the `TDatabaseBuilder` DataModule's DFM file and executed via `TTConnection.Execute`.

```pascal
procedure TMainForm.AfterConstruction;
begin
  inherited AfterConstruction;
  if FCreateDatabase then
    TDatabaseBuilder.BuildDatabase(FConnection);
end;
```

```pascal
class procedure TDatabaseBuilder.BuildDatabase(
  const AConnection: TTConnection);
var
  LDatabaseBuilder: TDatabaseBuilder;
begin
  LDatabaseBuilder := TDatabaseBuilder.Create(nil);
  try
    AConnection.Execute(LDatabaseBuilder.GetScript());
  finally
    LDatabaseBuilder.Free;
  end;
end;
```

## Loading Data (SelectAll)

`SelectAll<T>` loads every row from the mapped table into the provided list. Build that list with `CreateEntityList<T>`, which gives it the ownership the context calls for: with an identity map - the default, and what this form uses - the entities belong to the map and the list only refers to them; without one the list owns them and frees them when it is cleared or destroyed.

```pascal
procedure TMainForm.OpenButtonClick(Sender: TObject);
begin
  FContext.SelectAll<TTMasterData>(FMasterData);
  RefreshListView;
end;
```

## Inserting a Record

Inserting uses a modal dialog. The flow is:

1. `CreateEntity<T>` allocates a new entity with default values.
2. The user fills in the form fields.
3. `Insert<T>` persists the entity to the database (validation runs automatically).
4. The entity is added to the in-memory list.

```pascal
class function TEditDialog.Insert(
  const AContext: TTContext; const AList: TTList<TTMasterData>): Boolean;
var
  LDialog: TEditDialog;
  LEntity: TTMasterData;
begin
  LDialog := TEditDialog.Create(AContext, AList, nil);
  try
    result := (LDialog.ShowModal = mrOk);
    if result then
    begin
      LEntity := AContext.CreateEntity<TTMasterData>();
      LDialog.BindControlsToEntity(LEntity);
      AContext.Insert<TTMasterData>(LEntity);
      AList.Add(LEntity);
    end;
  finally
    LDialog.Free;
  end;
end;
```

!!! note
    Always use `CreateEntity<T>` to create new entities. Do not call `TTMasterData.Create` directly -- `CreateEntity<T>` initializes internal ORM state (sequence ID, version column) that the resolver needs.

## Updating a Record

Updating follows the same dialog pattern. The existing entity is passed to the dialog, the user edits the fields, and `Update<T>` persists the changes.

```pascal
class function TEditDialog.Edit(
  const AContext: TTContext;
  const AList: TTList<TTMasterData>;
  const AEntity: TTMasterData): Boolean;
var
  LDialog: TEditDialog;
begin
  LDialog := TEditDialog.Create(AContext, AList, AEntity);
  try
    result := (LDialog.ShowModal = mrOk);
    if result then
    begin
      LDialog.BindControlsToEntity(AEntity);
      AContext.Update<TTMasterData>(AEntity);
    end;
  finally
    LDialog.Free;
  end;
end;
```

The `[TVersionColumn]` attribute enables optimistic locking. If another user has modified the same record since it was loaded, the update will fail with an exception rather than silently overwriting their changes.

## Deleting a Record

The delete handler gets the selected entity from the ListView, asks for confirmation, then calls `Delete<T>` and removes the entity from the in-memory list.

```pascal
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
```

## ListView Binding

The list is a plain `TListView` designed on the form, columns included, and filled by [List Binding](../guide/list-binding.md): one `[TBindColumn]` per column on the field, in column order.

```pascal
[TBindColumn('ID')]
[TBindColumn('Firstname')]
[TBindColumn('Lastname')]
[TBindColumn('Company')]
[TBindColumn('Email')]
[TBindColumn('Phone')]
MasterDataListView: TListView;
```

```pascal
FBinding := TTListViewBinding<TTMasterData>.Create(Self, MasterDataListView);
```

The search box filters the list client-side: the entities the predicate accepts go to `Apply`, and a click on a column header sorts them.

```pascal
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
```

The edit and delete handlers read the entity of the selected row from `FBinding.Selected`.

## Cleanup

All owned objects are freed in reverse creation order. Note that `TTList<T>` owns nothing by itself: here the entities belong to the context's identity map, which is why the context is freed after the list and frees them with it.

```pascal
destructor TMainForm.Destroy;
begin
  if Assigned(FBinding) then
    FBinding.Free;
  FMasterData.Free;
  FContext.Free;
  FConnection.Free;
  inherited Destroy;
end;
```

!!! tip
    The demo project enables `ReportMemoryLeaksOnShutdown := True` in the `.dpr` file. This is a good practice during development to catch any entities or connections that are not properly freed.

## Running the Demo

1. Open `Demos/Simple.SQLite/Demo.SQLite.dproj` in the Delphi IDE.
2. Build and run -- the `Test.db` database file is created automatically on first launch.
3. Click **Open** to load data, then use the **Insert**, **Edit**, and **Delete** buttons.
4. Use the search box to filter the ListView client-side.
