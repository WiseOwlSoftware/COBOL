- **D-ORDERING-TABLES — the default ordering table of each edition, and the data it is derived from (§2002:15.69.2 AR4 /
  §2014:15.79.2 AR5 / §2023:15.85.3 AR5)**: each edition names one table of ISO/IEC 14651 as the default of STANDARD-COMPARE, and
  the three tables order some texts differently (§2014:E.2 item 27: "The new table contains several additional characters which may
  affect the result of some comparisons"). Wise Owl COBOL holds a table for each name. No ISO/IEC 14651 table is read or shipped: UTS
  #10 (Unicode Collation Algorithm), "Synchronization with ISO/IEC 14651", states which version of the algorithm each edition of
  ISO/IEC 14651 is synchronized with, so the Default Unicode Collation Element Table (DUCET) of that version gives the weights.

  | `--std` | Default table | ISO/IEC 14651 | UCA version |
  |---|---|---|---|
  | 2002 | `ISO14651_2002_TABLE1` | 2001 with Amendment 1 | 3.1.1 |
  | 2014 | `ISO14651_2010_TABLE1` | 2011 | 6.0.0 |
  | 2023 | `ISO 14651_2020_TABLE1` | 2020 | 13.0.0 |

  Each has four levels: base letter, accent, case, and a fourth at which the characters the DUCET marks variable (spaces,
  punctuation, most symbols) are weighed, which levels 1 to 3 ignore. **What a program sees:** at the default level `^` and `` ` ``
  come before `-` at 2002 and 2014 and after it at 2023; `ø` and `ð` are letters of their own after `o` and `d` at 2002, and an `o`
  and a `d` that differ at level 2 from 2014 on. The other ASCII characters compare alike at the three editions.
  **A character the table does not list**, one assigned in a later version of Unicode among them, follows every listed character, in
  code point order, the CJK ideographs before the rest (UTS #10, "Implicit Weights"). **A table by name:** `ORDER TABLE
  ordering-name-1 IS literal-9` selects any of the three at any edition from 2002 (A.1 item 42). A locale tag there, and every
  locale-based collation (`ALPHABET ... IS LOCALE`, LOCALE-COMPARE), uses the CLDR release 48 collation (UCA 17.0.0) at every
  edition: no edition names a table for those. <!-- maintainers: Pinned by `pb7768_standard_compare_table_of_2002`, `_2014` and `_2023`,
  `pb7768_order_table_names_an_edition_table`, and over every entry of the three DUCETs by `DefaultOrderingTableTests`. -->
