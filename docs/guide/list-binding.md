# List Binding

`TTListViewBinding<T>` fills a VCL `TListView` with a list of entities: one row per entity, one column per property. It is meant for the lists of a desktop application, where the user looks for a row, sorts by a column and opens the row to edit it. Editing happens in a detail form, with [Field Binding](binding.md); to edit directly in a grid, use [TTDataset](dataset.md) with a `TDBGrid`.

Like field binding it is a **snapshot**: `Apply` fills the list from the entities you give it, and the list does not follow later changes until you call `Apply` again.

## Packages

| Unit | Package | Requires | Contents |
|---|---|---|---|
| `Trysil.Binding.List` | `Trysil.Binding` | `rtl`, `dbrtl`, `Trysil` | `TTListBinding<T>`: columns, values, sorting and selection, with no VCL or FMX unit |
| `Trysil.Binding.Vcl.ListView` | `Trysil.Binding.Vcl` | `rtl`, `vcl`, `Trysil`, `Trysil.Binding` | `TTListViewBinding<T>`: the binding for the VCL `TListView` |

`TTListViewBinding<T>` is the only control supported today. The control-specific part is small, so other controls, FMX ones included, can come as further descendants of `TTListBinding<T>`.

## Columns

Design the columns of the `TListView` in the IDE as usual, with `ViewStyle` set to `vsReport`: caption, width and alignment stay in the form designer. The binding only says what each column shows.

### With attributes

When the `TListView` is a field of the form, declare one `[TBindColumn]` per column on that field, in the order of the columns:

```pascal
{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}

uses
  Trysil.Binding.Attributes,
  Trysil.Binding.Vcl.ListView;

type
  TOrdersForm = class(TForm)
    [TBindColumn('ID')]
    [TBindColumn('OrderDate', 'dd/mm/yyyy')]
    [TBindColumn('Customer.CompanyName')]
    [TBindColumn('Total', '#,##0.00')]
    OrdersListView: TListView;
```

```pascal
FOrdersBinding := TTListViewBinding<TOrder>.Create(Self, OrdersListView);
```

The first parameter is the object that holds the field, usually the form: the binding finds the field that points at the `TListView` and reads its attributes.

### In code

When the `TListView` is declared in a base form and inherited, the derived forms cannot add attributes to its field. Create the binding on the control alone and add the columns in code, in the same order:

```pascal
FOrdersBinding := TTListViewBinding<TOrder>.Create(ListView);
FOrdersBinding.AddColumn('ID');
FOrdersBinding.AddColumn('OrderDate', 'dd/mm/yyyy');
FOrdersBinding.AddColumn('Customer.CompanyName');
FOrdersBinding.AddColumn('Total', '#,##0.00');
```

### What a column shows

- **The property path.** A name such as `OrderDate`, or a path with dots such as `Customer.CompanyName`, at any depth. A [`TTLazy<T>`](lazy-loading.md) along the path is loaded, as reading the property in code would load it: one query per row the first time. For a long list prefer a [JOIN entity](joins.md) that has the name as a column of its own. An empty link, a `nil` object or a lazy reference without key, gives an empty cell.
- **The format**, optional. A date or time uses `FormatDateTime`, a number `FormatFloat`. Without a format the value goes through the [converters](binding.md#converters) of field binding, and a string as it is.
- **[Nullable](nullable.md) values** are shown by their value; a null one gives an empty cell.

The number of columns declared must match the number of columns of the `TListView`. With attributes it is checked when the binding is created, in code at every `Apply`: a mismatch raises `ETBindingColumnCount`, no column at all `ETBindingColumnsNotFound`.

## Filling, Selecting, Reloading

```pascal
FContext.Select<TOrder>(FOrders, LFilter);
FOrdersBinding.Apply(FOrders);              // one row per order

LOrder := FOrdersBinding.Selected;          // TOrder, nil without selection
FOrdersBinding.Select(LOrder);              // selects that entity
```

- `Apply` takes any `TEnumerable<T>`: a `TTList<T>`, a `TObjectList<T>`, the result of a filter. The entities stay yours: the binding keeps only references to them until the next `Apply`, so a list freed or read again must be followed by an `Apply`.
- `Selected` is typed: no cast from the list item.
- The selection survives an `Apply` when the selected entity is still in the new list.

After a reload the entities are new objects, so find the row by key with the predicate form of `Select`, which selects the first row the predicate accepts, and none if no row does:

```pascal
LID := LOrder.ID;
if TOrderDialog.Edit(FContext, LOrder) then
begin
  LoadOrders;
  FOrdersBinding.Select(
    function(const AOrder: TOrder): Boolean
    begin
      result := AOrder.ID = LID;
    end);
end;
```

## Events

The binding adds no events. Use the ones of the `TListView`, `OnSelectItem` and `OnDblClick`, and read `Selected` inside them:

```pascal
procedure TOrdersForm.OrdersListViewDblClick(Sender: TObject);
begin
  EditOrder(FOrdersBinding.Selected);
end;
```

One row at a time: with `MultiSelect` the list still works, and `Selected` is the active row.

## Sorting

A click on a column header sorts the rows by that column; a second click on the same header reverses the order, and an arrow in the header shows the column and the direction.

- The rows are compared by their **value**, not by the text of the cell: numbers as numbers, dates as dates. Empty cells stay at the bottom in both directions.
- Only the rows on screen are sorted: the list you passed to `Apply` keeps its order.
- The sort is kept by the next `Apply`.
- `Sort(AColumn, ADescending)` sorts from code.
- `SortOnColumnClick := False` turns the header clicks off, for a list that must keep the order it was given.

To sort, the binding takes the `OnColumnClick` event of the `TListView`. A handler you assigned before creating the binding is still called, after the sort, and is put back when the binding is freed. Free the binding before the `TListView`, for example in the `OnDestroy` of the form.

## Key Points

- **Display and selection** - editing goes through a detail form with [Field Binding](binding.md).
- **Snapshot** - call `Apply` again after a change.
- **Columns from the IDE** - the binding only says which property each column shows.
- **Typed selection** - `Selected` and `Select` work with entities, not list items.
