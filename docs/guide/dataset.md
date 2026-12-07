# Dataset

`TTDataset<T>` is a `TDataSet` over a list of entities. Connected to a `TDataSource`, it shows the entities of type `T` in data-aware controls - `TDBGrid`, `TDBEdit`, `TDBNavigator` - and writes the changes back through the [context](context.md).

It lives in the unit `Trysil.Dataset`, in the `Trysil.Binding` package, which requires `rtl`, `dbrtl` and the core `Trysil` package. To bind a single entity to plain controls, use [Field Binding](binding.md), in the same package.

## Opening a Dataset

The dataset reads its own entities. `Create(AContext)` reads every row, `Create(AContext, AFilter)` the rows of a [filter](filtering.md):

```pascal
uses
  Trysil.Dataset;

FCustomers := TTDataset<TCustomer>.Create(FContext);
DataSourceCustomers.DataSet := FCustomers;
FCustomers.Open;
```

```pascal
LFilter := FContext.CreateFilterBuilder<TCustomer>()
  .Where('City').Equal('Florence')
  .OrderByAsc('CompanyName')
  .Build;
FCustomers := TTDataset<TCustomer>.Create(FContext, LFilter);
```

The dataset does not take ownership of the context, which must live longer than the dataset. The dataset is a component without an owner: free it yourself.

## Fields

`Open` creates one field for each mapped column, named after the column, from the metadata of the entity (`TTContext.GetMetadata<T>`). The type of the field is the type of the column, with two exceptions that follow the type of the entity member: a `Currency` member is a `ftCurrency` field and a `TGUID` member a `ftGuid` field, on every database.

- A [nullable](nullable.md) member is a field that can be null: a null field writes a null nullable, and the other way round.
- A [`TTLazy<T>`](lazy-loading.md) member is a field that holds the key of the related entity. Writing the field changes the key of the relation.
- A memo or blob column is read and written through the usual `TBlobField` and `CreateBlobStream`.
- The primary key, the `[TVersionColumn]` and the [change tracking](entities.md) columns are read-only fields: Trysil fills them.

## Editing

`Edit`, `Insert`, `Append`, `Post`, `Cancel` and `Delete` work as on any dataset. The changes stay in memory, in a [session](sessions.md), until `ApplyUpdates`:

| Operation | What the dataset does |
|---|---|
| `Edit` | works on a copy of the entity; the entity in the list is untouched until `Post` |
| `Post` of an edit | validates the copy ([validation](validation.md) raises `ETValidationException`), then writes its values into the entity |
| `Insert` / `Append` | creates the entity with `CreateEntity<T>`, so it already has its primary key |
| `Cancel` | discards the copy, or the new entity |
| `Delete` | removes the entity from the list |
| `ApplyUpdates` | posts the record being edited, writes every insert, update and delete in one transaction, then reads the rows again and goes back to the record that was current |
| `CancelUpdates` | cancels the record being edited, discards the changes not applied and reads the rows again; on a closed dataset it opens it |

```pascal
FCustomers.Edit;
FCustomers.FieldByName('CompanyName').AsString := 'Lastrucci & C.';
FCustomers.Post;

FCustomers.ApplyUpdates;
```

A new record is added at the end of the list, wherever the cursor is, unless a `Comparison` is set (see below).

## Filtering in Memory

`Predicate` filters the rows already read, without going back to the database. It is a `TTPredicate<T>` (`Trysil.Generics.Collections`), the same type `TTList<T>.Where` takes, and receives the entity:

```pascal
FCustomers.Predicate :=
  function(const ACustomer: TCustomer): Boolean
  begin
    result := ACustomer.City = 'Florence';
  end;
```

The rows it refuses are skipped by the navigation, by `RecordCount`, by `Locate` and by `Lookup`. Setting it posts the record being edited and goes to the first row. Set it to `nil` to show every row again.

The dataset does not read `Filter`, `Filtered` or `OnFilterRecord`: the filter in memory is `Predicate`. To read fewer rows from the database, open the dataset with a `TTFilter`.

## Sorting in Memory

`Comparison` sorts the rows already read. It is a `TComparison<T>` (`System.Generics.Defaults`):

```pascal
FCustomers.Comparison :=
  function(const ALeft, ARight: TCustomer): Integer
  begin
    result := CompareText(ALeft.CompanyName, ARight.CompanyName);
  end;
```

The dataset sorts when the property is set, keeping the current record, at every `Open` and after every `Post`, so an edited or new record moves to its place. Setting it to `nil` stops the sorting: the rows keep their order until the dataset is read again.

## Locate and Lookup

`Locate` and `Lookup` have the signatures of `TDataSet`. They search the rows in memory, one or more fields separated by `;`, with `loCaseInsensitive` and `loPartialKey` on text fields:

```pascal
if FCustomers.Locate('CompanyName', 'lastrucci', [loCaseInsensitive, loPartialKey]) then
  ...

LCity := FCustomers.Lookup('ID', 42, 'City');
```

`Locate` posts the record being edited and moves to the row found. `Lookup` returns the values without moving the cursor, and `Null` when no row matches.

## Master and Detail

In Trysil the detail rows of an entity are a `TTLazyList<T>` inside the entity, mapped with [`[TDetailColumn]`](lazy-loading.md). The detail dataset shows that list, for the current record of the master:

```pascal
[TTable('Categories')]
[TSequence('CategoriesID')]
TCategory = class
strict private
  [TColumn('ID')]
  [TPrimaryKey]
  FID: TTPrimaryKey;

  [TColumn('Name')]
  FName: String;

  [TDetailColumn('ID', 'CategoryID')]
  FProducts: TTLazyList<TProduct>;
public
  property ID: TTPrimaryKey read FID;
  property Name: String read FName write FName;
  property Products: TTLazyList<TProduct> read FProducts;
end;
```

`CreateDetail<D>` creates the detail dataset. It takes a function that returns the list of a master entity:

```pascal
FCategories := TTDataset<TCategory>.Create(FContext);
FCategories.Open;

FProducts := FCategories.CreateDetail<TProduct>(
  function(const ACategory: TCategory): TTLazyList<TProduct>
  begin
    result := ACategory.Products;
  end);
FProducts.Open;
```

The function must return the `TTLazyList<T>` itself, mapped with `[TDetailColumn]` on the master: the entity has to expose it, not only its `List`. Any other list raises `ETException` when the detail opens.

The detail dataset is yours: free it, before or after the master. A master freed first closes its details.

What the detail does:

- **It follows the master.** When the master moves to another record, the detail posts the record being edited, **discards its changes not applied** and shows the list of the new record. When the master closes the detail closes, and it opens again with the master.
- **A new row gets the key of its master.** `Insert` on the detail writes the primary key of the current master into the detail column, whether it is an integer or a `TTLazy<T>`.
- **The master saves its details.** `ApplyUpdates` on the master writes the master and then every open detail, in one transaction: a new master and its new detail rows go to the database together, and an error on one of them leaves both unsaved. `ApplyUpdates` on the detail writes the detail only.

To keep the detail changes, apply them before the master moves: with `ApplyUpdates` on the master or on the detail.

## Limits

- `OldValue` is not supported.
- Without a `Comparison`, a new record is added at the end of the list.
- `Filter`, `Filtered` and `OnFilterRecord` are not read: the filter in memory is `Predicate`.
- The detail changes not applied are discarded when the master moves.
