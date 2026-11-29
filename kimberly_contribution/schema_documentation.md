# Schema Documentation — TEMPLATE (Kimberly)

Fill every TODO. This becomes report sections 3 (scenario + assumptions) and 5 (relational schema, FDs, 3NF, data dictionary). Types and names must match `SCHEMA_CONTRACT.md`, Maximilian's ERD and the final DDL **exactly**.

## 1. Business scenario (final version)

TODO — one page, revised per proposal feedback: what the restaurant does, who uses the information (kitchen manager, general manager), what it must track (vendors, ingredients with perishable/dry-good subtypes, dishes, recipes, transactions, line items), and the two or three questions it most wants answered.

## 2. Assumptions

TODO — bullet list. Start from these and edit:

- Each ingredient has exactly one primary vendor; a vendor may supply zero or many ingredients.
- Every ingredient is either perishable or a dry good, never both and never neither (total, disjoint specialization). MySQL cannot enforce this; the data satisfies it and is verified by a query.
- A dish has at least one recipe ingredient; an ingredient may be in zero or many dishes.
- A transaction has at least one line; a dish appears at most once per transaction (quantity records repeats). Not enforceable in SQL at insert time; verified by a query.
- `LineSubtotal` = `QuantitySold × StandardPrice` at the time of sale and `TotalAmount` = sum of the ticket's lines; both are stored for POS auditability and verified by a query.
- Recipe quantities are per one serving, in the ingredient's unit of measure.
- TODO: `UnitCost` statement once Decision 1 is made (added since the proposal because Q9 needs a cost attribute / rejected and Q9 reformulated).
- TODO: anything else the group assumed (prices change over time, no discounts modelled, no refunds modelled, …).

## 3. Relational schema (PKs in bold, FKs marked (fk))

TODO — confirm against the ERD and DDL:

```text
VENDOR(**VendorID**, VendorName, ContactName, Phone, Email)
INGREDIENT(**IngredientID**, IngredientName, UnitOfMeasure, CurrentStockQty, ReorderThreshold, [UnitCost], VendorID (fk → VENDOR))
PERISHABLE_INGREDIENT(**IngredientID** (fk → INGREDIENT), ExpirationDate, StorageTemperature, MaximumHoldingDays)
DRY_GOOD(**IngredientID** (fk → INGREDIENT), PantryAisle, BulkBagWeightLbs, SupplierPackageSize)
DISH(**DishID**, DishName, MenuCategory, StandardPrice, CostToMake)
RECIPE(**DishID** (fk → DISH), **IngredientID** (fk → INGREDIENT), QuantityRequired)
TRANSACTION(**TransactionID**, TransactionDateTime, TotalAmount, PaymentType)
TRANSACTION_LINE(**TransactionID** (fk → TRANSACTION), **DishID** (fk → DISH), QuantitySold, LineSubtotal)
```

Mapping decisions (TODO, one paragraph): 1:M VENDOR–INGREDIENT puts the FK on the many side; the two M:N relationships become associative relations with composite keys; the subtypes are separate relations sharing the supertype's key; `TRANSACTION` is a MySQL keyword so it is backticked in the scripts.

## 4. Functional dependencies and 3NF

| Relation | Functional dependencies | 3NF? Why |
|---|---|---|
| VENDOR | VendorID → VendorName, ContactName, Phone, Email | TODO (single-attribute key; no transitive dependency) |
| INGREDIENT | IngredientID → all other attributes | TODO (vendor attributes are not copied in → no transitive dependency) |
| PERISHABLE_INGREDIENT | IngredientID → ExpirationDate, StorageTemperature, MaximumHoldingDays | TODO |
| DRY_GOOD | IngredientID → PantryAisle, BulkBagWeightLbs, SupplierPackageSize | TODO |
| DISH | DishID → DishName, MenuCategory, StandardPrice, CostToMake | TODO |
| RECIPE | (DishID, IngredientID) → QuantityRequired | TODO (depends on the whole composite key → no partial dependency) |
| TRANSACTION | TransactionID → TransactionDateTime, TotalAmount, PaymentType | TODO (TotalAmount is a stored derived value — say so) |
| TRANSACTION_LINE | (TransactionID, DishID) → QuantitySold, LineSubtotal | TODO (whole key; price/date not copied in) |

## 5. Data dictionary

One row per column. Copy types from `SCHEMA_CONTRACT.md` §2.

| Table | Column | Type | NULL? | Allowed values / constraint | Meaning |
|---|---|---|---|---|---|
| VENDOR | VendorID | INT | No | PK | TODO |
| VENDOR | VendorName | VARCHAR(60) | No | UNIQUE | TODO |
| … | … | … | … | … | TODO — all 8 tables, every column |
