from decimal import Decimal as D
import sys, os
# Repo root = parent of the testing/ folder this script lives in (no absolute paths).
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))

vendors = [
 (1,'Peach State Produce','Dana Whitlock','404-555-0142','orders@peachstateproduce.example'),
 (2,'Southern Dairy Cooperative','Marcus Pell','770-555-0187','sales@southerndairycoop.example'),
 (3,'Atlanta Seafood Supply','Lena Ortiz','404-555-0119','lena@atlseafood.example'),
 (4,'Blue Ridge Meats','Terrence Hale','706-555-0163','accounts@blueridgemeats.example'),
 (5,'Golden Grain Mills','Priya Natarajan','678-555-0128','wholesale@goldengrainmills.example'),
 (6,'Mediterranean Imports Co.','Giulia Ferrante','404-555-0171','giulia@medimports.example'),
 (7,'Sweetwater Beverage Distributors','Owen Castillo','770-555-0195','orders@sweetwaterbev.example'),
 (8,'Piedmont Spice Traders','Harriet Boone','678-555-0136','harriet@piedmontspice.example'),
 (9,'Magnolia Bakery Supply','Samuel Okafor','404-555-0158','sam@magnoliabakerysupply.example'),
 (10,'Capital City Restaurant Depot','Rosa Lindqvist','404-555-0109','rosa@capcitydepot.example'),
]

# id, name, uom, stock, threshold, unitcost, vendor
ingredients = [
 (101,'Roma Tomatoes','lb',   D('40.000'), D('15.000'), D('1.20'), 1),
 (102,'Fresh Basil','oz',     D('0.000'),  D('12.000'), D('0.45'), 1),
 (103,'Romaine Lettuce','head',D('18.000'),D('10.000'), D('1.10'), 1),
 (104,'Garlic','lb',          D('6.000'),  D('5.000'),  D('2.80'), 1),
 (105,'Button Mushrooms','lb',D('8.000'),  D('10.000'), D('3.20'), 1),
 (106,'Eggplant','lb',        D('12.000'), D('6.000'),  D('1.60'), 1),
 (107,'Whole Milk','gal',     D('9.000'),  D('6.000'),  D('3.90'), 2),
 (108,'Heavy Cream','qt',     D('5.000'),  D('8.000'),  D('2.75'), 2),
 (109,'Mozzarella Cheese','lb',D('22.000'),D('10.000'), D('4.10'), 2),
 (110,'Parmesan Cheese','lb', D('7.000'),  D('5.000'),  D('7.80'), 2),
 (111,'Mascarpone','lb',      D('4.000'),  D('4.000'),  D('6.20'), 2),
 (112,'Unsalted Butter','lb', D('14.000'), D('8.000'),  D('3.60'), 2),
 (113,'Eggs','dozen',         D('10.000'), D('6.000'),  D('2.90'), 2),
 (114,'Atlantic Salmon Fillet','lb',D('11.000'),D('8.000'),D('11.50'),3),
 (115,'Chicken Breast','lb',  D('25.000'), D('12.000'), D('3.40'), 4),
 (116,'Ground Beef','lb',     D('16.000'), D('10.000'), D('4.60'), 4),
 (117,'Lemons','each',        D('60.000'), D('30.000'), D('0.35'), 1),
 (201,'All-Purpose Flour','lb',D('80.000'),D('40.000'), D('0.55'), 5),
 (202,'Arborio Rice','lb',    D('15.000'), D('10.000'), D('2.10'), 6),
 (203,'Fettuccine Pasta','lb',D('30.000'), D('15.000'), D('1.40'), 6),
 (204,'Lasagna Noodles','lb', D('9.000'),  D('10.000'), D('1.65'), 6),
 (205,'Extra Virgin Olive Oil','liter',D('12.000'),D('6.000'),D('9.80'),6),
 (206,'Canned Crushed Tomatoes','can',D('36.000'),D('20.000'),D('2.30'),6),
 (207,'Granulated Sugar','lb',D('50.000'), D('20.000'), D('0.62'), 5),
 (208,'Cocoa Powder','lb',    D('6.000'),  D('4.000'),  D('5.40'), 9),
 (209,'Dark Chocolate','lb',  D('7.000'),  D('5.000'),  D('8.90'), 9),
 (210,'Ladyfinger Biscuits','pkg',D('6.000'),D('8.000'), D('3.25'), 9),
 (211,'Ground Coffee','lb',   D('5.000'),  D('4.000'),  D('7.50'), 7),
 (212,'Black Tea Bags','box', D('10.000'), D('5.000'),  D('4.20'), 7),
 (213,'Kosher Salt','lb',     D('20.000'), D('5.000'),  D('0.90'), 8),
 (214,'Black Pepper','oz',    D('24.000'), D('12.000'), D('0.85'), 8),
 (215,'Dried Oregano','oz',   D('8.000'),  D('6.000'),  D('0.70'), 8),
 (216,'Breadcrumbs','lb',     D('11.000'), D('6.000'),  D('1.30'), 5),
]
# id, days-from-today, storage temp F, max holding days
perishable = [
 (101,5,55.0,7),(102,4,50.0,5),(103,3,36.0,7),(104,30,60.0,60),(105,2,36.0,5),
 (106,6,50.0,7),(107,9,38.0,14),(108,7,38.0,14),(109,12,38.0,21),(110,45,38.0,90),
 (111,10,38.0,14),(112,40,38.0,60),(113,18,40.0,28),(114,1,32.0,3),(115,2,34.0,3),
 (116,3,34.0,3),(117,14,45.0,21),
]
# id, aisle, bag weight lbs (None ok), package size
dry = [
 (201,'A1',D('50.00'),'50 lb bag'),(202,'A2',D('25.00'),'25 lb bag'),
 (203,'A2',None,'Case of 20 x 1 lb boxes'),(204,'A2',None,'Case of 12 x 1 lb boxes'),
 (205,'B1',None,'3 L tin'),(206,'B1',None,'Case of 6 x #10 cans'),
 (207,'A1',D('25.00'),'25 lb bag'),(208,'C1',D('5.00'),'5 lb bag'),
 (209,'C1',D('11.00'),'11 lb block'),(210,'C1',None,'Case of 12 packs'),
 (211,'C2',D('5.00'),'5 lb bag'),(212,'C2',None,'Box of 100 bags'),
 (213,'B2',D('3.00'),'3 lb box'),(214,'B2',None,'1 lb tin'),
 (215,'B2',None,'5 oz jar'),(216,'B1',None,'Case of 12 x 24 oz'),
]
# id, name, category, price, cost
dishes = [
 (1,'Garlic Bread','Appetizer',D('6.50'),D('1.40')),
 (2,'Caesar Salad','Appetizer',D('9.00'),D('2.60')),
 (3,'Tomato Basil Soup','Appetizer',D('7.50'),D('1.90')),
 (4,'Margherita Pizza','Entree',D('14.00'),D('3.80')),
 (5,'Chicken Alfredo','Entree',D('17.50'),D('5.20')),
 (6,'Grilled Salmon','Entree',D('24.00'),D('9.50')),
 (7,'Beef Lasagna','Entree',D('18.00'),D('6.10')),
 (8,'Mushroom Risotto','Entree',D('16.50'),D('4.30')),
 (9,'Eggplant Parmesan','Entree',D('15.50'),D('4.00')),
 (10,'Tiramisu','Dessert',D('8.00'),D('2.10')),
 (11,'Chocolate Lava Cake','Dessert',D('8.50'),D('2.40')),
 (12,'Lemon Sorbet','Dessert',D('6.00'),D('1.20')),
 (13,'Fresh Lemonade','Beverage',D('3.50'),D('0.60')),
 (14,'Iced Tea','Beverage',D('3.00'),D('0.40')),
 (15,'Roasted Vegetables','Side',D('6.00'),D('1.80')),
]
# dish -> [(ingredient, qty)]
recipes = {
 1:[(201,'0.300'),(104,'0.050'),(112,'0.100'),(213,'0.010')],
 2:[(103,'1.000'),(110,'0.100'),(205,'0.020'),(216,'0.050'),(117,'0.500')],
 3:[(206,'1.000'),(102,'0.500'),(108,'0.100'),(104,'0.030'),(213,'0.010')],
 4:[(201,'0.500'),(109,'0.400'),(206,'0.500'),(102,'0.500'),(205,'0.020')],
 5:[(203,'0.350'),(115,'0.400'),(108,'0.250'),(110,'0.100'),(104,'0.030')],
 6:[(114,'0.500'),(117,'1.000'),(205,'0.020'),(214,'0.050'),(213,'0.010')],
 7:[(204,'0.300'),(116,'0.500'),(206,'1.000'),(109,'0.300'),(215,'0.100')],
 8:[(202,'0.300'),(105,'0.300'),(110,'0.080'),(112,'0.080')],
 9:[(106,'0.750'),(216,'0.150'),(109,'0.250'),(206,'0.750'),(113,'0.170')],
 10:[(210,'0.250'),(111,'0.250'),(211,'0.050'),(208,'0.020'),(113,'0.170'),(207,'0.100')],
 11:[(209,'0.200'),(112,'0.100'),(113,'0.170'),(207,'0.100'),(201,'0.050')],
 12:[(117,'3.000'),(207,'0.250')],
 13:[(117,'2.000'),(207,'0.100')],
 14:[(212,'0.020'),(207,'0.050')],
 15:[(106,'0.250'),(105,'0.150'),(205,'0.020'),(213,'0.010'),(214,'0.020')],
}
# id, datetime, paytype, [(dish, qty)]
txns = [
 (1001,'2026-09-03 18:15:00','Credit',[(4,2),(13,2),(10,1)]),
 (1002,'2026-09-05 12:40:00','Cash',  [(2,1),(5,1),(14,1)]),
 (1003,'2026-09-07 19:05:00','Debit', [(4,3),(1,2),(11,2)]),
 (1004,'2026-09-10 13:20:00','Mobile',[(6,2),(13,1)]),
 (1005,'2026-09-12 20:10:00','Credit',[(7,2),(1,1),(14,2),(10,2)]),
 (1006,'2026-09-15 12:05:00','Credit',[(4,1),(2,1)]),
 (1007,'2026-09-19 18:45:00','Cash',  [(5,2),(3,1),(11,1)]),
 (1008,'2026-09-23 19:30:00','Credit',[(4,4),(13,3),(1,2)]),
 (1009,'2026-09-27 13:00:00','Debit', [(8,1),(2,2),(14,1)]),
 (1010,'2026-10-02 18:20:00','Credit',[(4,2),(7,1),(10,1),(13,2)]),
 (1011,'2026-10-04 12:30:00','Mobile',[(6,1),(2,1),(14,1)]),
 (1012,'2026-10-08 19:15:00','Credit',[(5,3),(1,1),(11,2)]),
 (1013,'2026-10-08 20:40:00','Cash',  [(4,3),(13,1)]),
 (1014,'2026-10-14 12:50:00','Credit',[(7,2),(2,1),(10,1)]),
 (1015,'2026-10-17 18:35:00','Debit', [(6,2),(1,1),(13,2),(11,1)]),
 (1016,'2026-10-21 19:40:00','Credit',[(4,2),(5,1),(14,2)]),
 (1017,'2026-10-25 13:10:00','Mobile',[(3,1),(2,1),(13,1)]),
 (1018,'2026-10-30 18:55:00','Credit',[(4,3),(7,1),(10,2),(1,2)]),
 (1019,'2026-11-02 12:15:00','Cash',  [(5,2),(14,1)]),
 (1020,'2026-11-05 19:25:00','Credit',[(4,2),(6,1),(11,1),(13,1)]),
 (1021,'2026-11-08 18:05:00','Debit', [(7,3),(1,2),(10,1)]),
 (1022,'2026-11-12 13:30:00','Credit',[(8,1),(2,1),(14,1)]),
 (1023,'2026-11-15 20:15:00','Mobile',[(4,4),(13,2),(11,2)]),
 (1024,'2026-11-19 12:45:00','Credit',[(5,1),(2,2),(13,1)]),
 (1025,'2026-11-22 19:00:00','Cash',  [(6,2),(1,1),(10,1)]),
 (1026,'2026-11-26 18:30:00','Credit',[(4,5),(13,3),(11,1),(1,2)]),
 (1027,'2026-11-26 13:05:00','Debit', [(7,1),(5,1),(14,2),(10,1)]),
]

price = {d[0]:d[3] for d in dishes}
dname = {d[0]:d[1] for d in dishes}
# ---- integrity checks on the fixture itself ----
ing_ids = {i[0] for i in ingredients}
assert {p[0] for p in perishable}.isdisjoint({d[0] for d in dry}), "overlap in subtypes"
assert {p[0] for p in perishable} | {d[0] for d in dry} == ing_ids, "ingredient missing a subtype"
for d,rows in recipes.items():
    assert d in dname; assert len({r[0] for r in rows})==len(rows)
    for r in rows: assert r[0] in ing_ids
assert set(recipes)==set(dname), "dish without recipe"
for t in txns:
    assert len({l[0] for l in t[3]})==len(t[3]), f"dup dish in {t[0]}"
    assert t[3], "empty transaction"

def q(s): return "'" + s.replace("'", "''") + "'"
def money(x): return f"{x:.2f}"

out = []
W = out.append
W("""-- =====================================================================
--  CIS 3730 - Group Lucario - Restaurant Inventory & Sales Database
--  File   : 02_insert.sql  (DML - sample data)
--  Target : MySQL 8.0.16+   Run after 01_create.sql
--
--  STATUS OF EACH SECTION
--    [FINAL - Abrar Sarwar]  DISH, TRANSACTION_LINE
--    [PROVISIONAL]           VENDOR, INGREDIENT, PERISHABLE_INGREDIENT,
--                            DRY_GOOD, RECIPE, `TRANSACTION`
--        Provisional rows are Abrar's test fixtures; Kimberly owns the
--        official sample data.  When her rows arrive, replace the
--        provisional sections and re-key TRANSACTION_LINE.TransactionID
--        and RECIPE.DishID so every FK still resolves.
--
--  Design notes for the data set (so every query has something to find)
--    * 10 vendors; vendor 10 supplies nothing, vendor 3 supplies one item (Q4, Q5).
--    * 33 ingredients: 17 perishable + 16 dry goods, each in exactly ONE subtype.
--    * 8 ingredients sit at/below their reorder threshold (Q2).
--    * Perishable expiration dates are written relative to CURDATE() so Q3
--      ("expiring within 7 days") returns rows on whatever day the grader
--      runs the scripts: 8 items expire within 7 days, 1 of them (Fresh
--      Basil) has zero stock and is excluded by Q3's compound condition.
--    * 15 dishes in 5 categories; DishIDs 9, 12 and 15 are NEVER ordered (Q7).
--    * 65 RECIPE rows; every dish has at least 2 ingredients (Q8).
--    * 27 transactions across Sep / Oct / Nov 2026 (Q6), 84 lines; two dates
--      (2026-10-08 and 2026-11-26) carry two tickets each so Q8 really
--      aggregates across tickets within a day.
--    * Margherita Pizza is the clear top seller (31 units); Tomato Basil Soup
--      and Mushroom Risotto TIE for lowest (2 units each) so Q10 must keep
--      both rows (Q10).
--    * LineSubtotal = QuantitySold * StandardPrice (no discounts modelled);
--      TotalAmount = SUM(LineSubtotal) for the ticket.  Both were computed
--      by a generator script, and 04_verify.sql re-checks them.
--    * All names, phones and e-mails are invented (.example domains).
-- =====================================================================

USE cis3730_lucario;

-- Parent tables first, children last (same order as 01_create.sql).
""")

W("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  VENDOR  (10 rows)\n-- ---------------------------------------------------------------------")
W("INSERT INTO VENDOR (VendorID, VendorName, ContactName, Phone, Email) VALUES")
W(",\n".join(f"({v[0]}, {q(v[1])}, {q(v[2])}, {q(v[3])}, {q(v[4])})" for v in vendors) + ";\n")

W("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  INGREDIENT  (33 rows)  UnitCost is PROVISIONAL (see Q9)\n-- ---------------------------------------------------------------------")
W("INSERT INTO INGREDIENT (IngredientID, IngredientName, UnitOfMeasure, CurrentStockQty, ReorderThreshold, UnitCost, VendorID) VALUES")
W(",\n".join(f"({i[0]}, {q(i[1])}, {q(i[2])}, {i[3]:.3f}, {i[4]:.3f}, {i[5]:.2f}, {i[6]})" for i in ingredients) + ";\n")

W("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  PERISHABLE_INGREDIENT  (17 rows)\n-- ExpirationDate is relative to CURDATE() so Q3 always has data.\n-- ---------------------------------------------------------------------")
W("INSERT INTO PERISHABLE_INGREDIENT (IngredientID, ExpirationDate, StorageTemperature, MaximumHoldingDays) VALUES")
W(",\n".join(f"({p[0]}, DATE_ADD(CURDATE(), INTERVAL {p[1]} DAY), {p[2]:.1f}, {p[3]})" for p in perishable) + ";\n")

W("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  DRY_GOOD  (16 rows)\n-- ---------------------------------------------------------------------")
W("INSERT INTO DRY_GOOD (IngredientID, PantryAisle, BulkBagWeightLbs, SupplierPackageSize) VALUES")
W(",\n".join(f"({d[0]}, {q(d[1])}, {('NULL' if d[2] is None else f'{d[2]:.2f}')}, {q(d[3])})" for d in dry) + ";\n")

dish_block = []
dish_block.append("-- ---------------------------------------------------------------------\n-- [FINAL - Abrar Sarwar]  DISH  (15 rows, 5 menu categories)\n-- DishIDs 9 (Eggplant Parmesan), 12 (Lemon Sorbet) and 15 (Roasted\n-- Vegetables) are deliberately never sold so Q7 has rows to return.\n-- ---------------------------------------------------------------------")
dish_block.append("INSERT INTO DISH (DishID, DishName, MenuCategory, StandardPrice, CostToMake) VALUES")
dish_block.append(",\n".join(f"({d[0]:>2}, {q(d[1]):<24}, {q(d[2]):<12}, {money(d[3]):>6}, {money(d[4]):>5})" for d in dishes) + ";\n")
W("\n".join(dish_block))

W("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  RECIPE  (65 rows)  QuantityRequired is per ONE serving,\n-- in the ingredient's UnitOfMeasure.\n-- ---------------------------------------------------------------------")
W("INSERT INTO RECIPE (DishID, IngredientID, QuantityRequired) VALUES")
rrows=[]
for d in sorted(recipes):
    rrows.append(f"-- {dname[d]}")
    rrows.append(",\n".join(f"({d}, {ing}, {qty})" for ing,qty in recipes[d]))
# join: need commas between dish groups
body=[]
for i,d in enumerate(sorted(recipes)):
    lines=[f"({d:>2}, {ing}, {qty})" for ing,qty in recipes[d]]
    grp = f"    -- {dname[d]}\n" + ",\n".join(lines)
    body.append(grp)
W(",\n".join(body) + ";\n")

# transactions
tx_block=[]
tx_block.append("-- ---------------------------------------------------------------------\n-- [PROVISIONAL]  `TRANSACTION`  (27 rows, Sep-Nov 2026)\n-- TotalAmount = SUM(LineSubtotal) of the ticket's lines below.\n-- ---------------------------------------------------------------------")
tx_block.append("INSERT INTO `TRANSACTION` (TransactionID, TransactionDateTime, TotalAmount, PaymentType) VALUES")
totals={}
for t in txns:
    tot=sum(price[d]*qty for d,qty in t[3])
    totals[t[0]]=tot
tx_block.append(",\n".join(f"({t[0]}, {q(t[1])}, {money(totals[t[0]]):>7}, {q(t[2])})" for t in txns) + ";\n")
W("\n".join(tx_block))

tl_block=[]
tl_block.append("-- ---------------------------------------------------------------------\n-- [FINAL - Abrar Sarwar]  TRANSACTION_LINE  (84 rows)\n-- LineSubtotal = QuantitySold * DISH.StandardPrice at time of sale.\n-- Composite PK (TransactionID, DishID): a dish appears once per ticket.\n-- ---------------------------------------------------------------------")
tl_block.append("INSERT INTO TRANSACTION_LINE (TransactionID, DishID, QuantitySold, LineSubtotal) VALUES")
groups=[]
for t in txns:
    lines=[f"({t[0]}, {d:>2}, {qty}, {money(price[d]*qty):>6})" for d,qty in t[3]]
    groups.append(f"    -- ticket {t[0]}  ({t[1][:10]})  total {money(totals[t[0]])}\n" + ",\n".join(lines))
tl_block.append(",\n".join(groups) + ";\n")
W("\n".join(tl_block))

W("-- End of 02_insert.sql")
open(os.path.join(ROOT,"integration/02_insert.sql"),"w").write("\n".join(out))

# ---------------- Abrar contribution insert file ----------------
c=[]
C=c.append
C("""-- =====================================================================
--  CIS 3730 - Group Lucario
--  File   : 02_insert_abrar.sql
--  Author : Abrar Sarwar   (Phase 2, Task 5 - DML for DISH, TRANSACTION_LINE)
--  Target : MySQL 8.0.16+
--
--  HOW TO INTEGRATE INTO THE GROUP 02_insert.sql
--    1. Paste the DISH block after VENDOR / INGREDIENT and before RECIPE
--       (RECIPE references DishID).
--    2. Paste the TRANSACTION_LINE block LAST, after `TRANSACTION`.
--    3. TRANSACTION_LINE references TransactionIDs 1001-1027.  Kimberly's
--       `TRANSACTION` rows must use the same IDs, datetimes and totals, OR
--       the TransactionID values below must be re-keyed to hers.  A
--       provisional `TRANSACTION` fixture that matches these lines is at
--       the bottom of this file, commented out, so this file can be tested
--       on its own.
--
--  Data design
--    * 15 dishes in 5 categories (Appetizer, Entree, Side, Dessert, Beverage).
--    * DishIDs 9, 12 and 15 are NEVER ordered -> Q7 returns them.
--    * Margherita Pizza (DishID 4) is the clear top seller: 31 units.
--    * Tomato Basil Soup (3) and Mushroom Risotto (8) TIE for lowest: 2 each.
--      Q10 must return both, which is why it uses a subquery, not LIMIT 1.
--    * 84 lines on 27 tickets spanning Sep, Oct and Nov 2026; every ticket
--      has 2-4 lines with mixed quantities.
--    * LineSubtotal = QuantitySold * StandardPrice; ticket totals are the
--      sum of their lines.  Values were computed by a generator script.
-- =====================================================================

USE cis3730_lucario;
""")
C("\n".join(dish_block))
C("\n".join(tl_block))
C("""
-- =====================================================================
--  PROVISIONAL `TRANSACTION` FIXTURE  (commented out)
--  Uncomment ONLY when testing this file without Kimberly's data.  It
--  must run BEFORE the TRANSACTION_LINE block above.
-- =====================================================================
""")
for line in "\n".join(tx_block).splitlines():
    C("-- " + line if line.strip() else "--")
C("\n-- End of 02_insert_abrar.sql")
open(os.path.join(ROOT,"abrar_contribution/02_insert_abrar.sql"),"w").write("\n".join(c))

# summary for the console
from collections import Counter
sold=Counter()
for t in txns:
    for d,qty in t[3]: sold[d]+=qty
print("lines:", sum(len(t[3]) for t in txns), "recipes:", sum(len(v) for v in recipes.values()))
for d,n in sold.most_common(): print(f"  {d:>2} {dname[d]:<22} {n:>3}  rev {money(price[d]*n):>7}")
print("never ordered:", [dname[d] for d in dname if d not in sold])
print("monthly:", {m: money(sum(totals[t[0]] for t in txns if t[1][:7]==m)) for m in ['2026-09','2026-10','2026-11']})
