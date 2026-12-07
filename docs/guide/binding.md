# Field Binding

`TTBinding` binds a **single entity** to plain UI controls (VCL or FMX). It lives in the `Trysil.Binding` package and is meant for detail forms built from ordinary controls: edits, labels, combo boxes. To show a list of entities in a `TListView`, use [List Binding](list-binding.md); to edit them in data-aware controls, such as a `TDBGrid`, use [TTDataset](dataset.md), in the same package.

The core is **framework-neutral**: it binds any `TObject` by property name via RTTI, so it works with both VCL and FMX. The `Trysil.Binding` package requires `rtl`, `dbrtl` and the core `Trysil` package, with no dependency on `Vcl` or `Fmx`.

## Snapshot Model

Binding is **snapshot, not live**: there are no observers and no automatic two-way sync. You drive three explicit operations:

| Method | Direction | Purpose |
|---|---|---|
| `Apply` | entity to controls | show the current record |
| `Retrieve` | controls to entity | read the edited values back |
| `Populate` | source list to lookup | fill combo/lookup items |

Binding is not live because in Delphi the entity to UI direction cannot be made observable without dynamic proxies (the same limit behind the full-clone design of [Sessions](sessions.md)).

## Attributes

Declare the binding on the form's control fields:

```pascal
[TBind('Name', 'Text')]
FNameEdit: TEdit;

[TBind('CreatedAt', 'Caption')]
FCreatedAtLabel: TLabel;

[TBindLookup('CountryID', 'Name', 'ID')]
FCountryCombo: TComboBox;
```

- `[TBind('EntityProperty', 'ControlProperty')]` carries **both** property names, so the control-specific choice (`Caption` vs `Text`) stays in the attribute and the core stays neutral.
- `[TBindLookup('EntityProperty', 'DisplayProperty', 'KeyProperty')]` binds a combo: `EntityProperty` is the foreign key on the entity, while `DisplayProperty` and `KeyProperty` are properties of the items in the source list.

The attributes are in `Trysil.Binding.Attributes`. Add `{$WARN UNKNOWN_CUSTOM_ATTRIBUTE ERROR}` to units that use them to catch typos at compile time.

## Creating a Binding

Pass the entity and the container (form). The container's published control fields are scanned for `[TBind]` / `[TBindLookup]` and wired automatically:

```pascal
LBinding := TTBinding.Create(LCustomer, Self);
```

Or wire fields manually:

```pascal
LBinding := TTBinding.Create(LCustomer);
LBinding.Bind('Name', EditName, 'Text');
LBinding.BindLookup('CountryID', ComboCountry, LCountries, 'Name', 'ID');
```

## Typical Flow

```pascal
LBinding := TTBinding.Create(LCustomer, Self);
try
  LBinding.SetLookupSource('CountryID', LCountries);
  LBinding.Populate;   // fill combos once
  LBinding.Apply;      // show the current record

  // ... the user edits the controls ...

  LBinding.Retrieve;   // read edits back into the entity
  LContext.Save<TCustomer>(LCustomer);
finally
  LBinding.Free;
end;
```

The lookup source list is supplied at runtime with `SetLookupSource` (it cannot be a compile-time attribute constant). Use `Repopulate('CountryID', LNewList)` to swap the source and refresh the combo.

### Key vs Object Lookups

The lookup mode is chosen automatically from the bound property type:

- **Key lookup** - the entity property is a scalar foreign key (e.g. `CountryID: Integer`). The combo stores the source items' `KeyProperty` values and matches / writes by value.
- **Object lookup** - the entity property is an object (a `[TRelation]` / `TTLazy<T>` target, e.g. `Customer: TCustomer`). The combo matches and writes the selected item **by reference**, so you bind directly to the related entity. In this mode `KeyProperty` is ignored (matching is by object identity), and the source objects are also placed in the combo's `Items.Objects`.

```pascal
[TBindLookup('Customer', 'CompanyName', 'ID')]  // Customer is a TCustomer relation
FCustomerCombo: TComboBox;
```

## Converters

Types are reconciled by a name-based converter registry (`Trysil.Binding.Converter`) with built-in converters for `Integer`, `Int64`, `Double`, `TDateTime`, and `Boolean` to and from `String`, resolved automatically. String aliases such as VCL `TCaption` are handled transparently, so binding a `String` entity property to a `TEdit.Text` (`TCaption`) needs no converter.

Register a custom converter, or force one on a specific field:

```pascal
TTBindingConverterRegistry.Instance.RegisterConverter<TMyType, String>(
  TMyTypeBindingConverter);

LBinding.Bind('Price', EditPrice, 'Text', TMoneyBindingConverter);
```

## Nullable Properties

[Nullable](nullable.md) entity properties (`TTNullable<T>`) are handled by unwrapping to the inner type for display and wrapping back on retrieve:

- a value is shown through the converter for the inner type
- a null nullable clears a string control
- an empty string on a string control becomes a null nullable on `Retrieve`

## Exceptions

| Exception | Raised when |
|---|---|
| `ETBindingPropertyNotFound` | the property does not exist on the entity or the control |
| `ETBindingConverterRequired` | incompatible types with no registered converter |
| `ETBindingLookupNotFound` | `SetLookupSource` / `Repopulate` on a property that is not bound as a lookup |

## Key Points

- **One entity per binding** - `TTBinding` is for detail forms; for lists use [List Binding](list-binding.md), for editable grids [TTDataset](dataset.md).
- **Snapshot** - call `Apply` / `Retrieve` explicitly; there is no live sync.
- **Neutral core** - the same binding code works for VCL and FMX; only the control types differ.
