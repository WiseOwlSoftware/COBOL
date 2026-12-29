# DESIGN - screen handling (the SCREEN SECTION, ACCEPT and DISPLAY of a screen, SET ATTRIBUTE)

> **Status: BUILT and CLAIMED.** The module is claimed whole at 2002, 2014 and 2023 (`docs/conformance/5/A.4.2.md`; section 11, row
> 2002-DOC-B.3-1, and section 14 of the conformance statement). The choices of section 2.14 are the determinations of
> `docs/conformance/7/` (rows I1 to I11, I13) and `docs/conformance/3/` and `3.1/` (`D-SCREEN-…`, rows I12 and U1 to U10), and the
> user manual's chapter is `docs/manual/user-guide/screens.md`. Sections 7 and 8 say what the claim obliged and the order the
> module was built in. Section 9 lists the decisions that are the owner's; every other choice here is the codebase's (CLAUDE.md,
> Ownership). Every quotation of a standard in this document passed `python scripts/spec/cite.py --check`. Section 11 separates
> what was measured from what is not.

## 1. Scope and authority

Screen handling is one module with seven source shapes: the SCREEN SECTION and its screen description entries, the SPECIAL-NAMES `CURSOR`
and `CRT STATUS` clauses, the screen format of ACCEPT (format 3) and of DISPLAY (format 2), `SET screen-name ATTRIBUTE` (SET format 6), the
`SCREEN` target of the OPTIONS paragraph's INITIALIZE clause, and the EC-SCREEN exception-names wherever a program writes one.

| Edition | Status of the module in the text | The claim rule |
|---|---|---|
| 1985 | Absent. | Nothing to claim; the constructs are refused as later-edition language. |
| 2002 | Processor-dependent: "are dependent on the functionality of the processor" (§2002:B.3 item 1). | "When standard-conforming support is claimed for a specific processor-dependent language element, all associated syntax and functionality required for that language element shall be implemented" (§2002:3.1.5). |
| 2014 | Optional, Annex A.4.1 (26 items; the SECURE clause is not in the list). | §2014:A.4, same words as 2023. |
| 2023 | Optional, Annex A.4.2 (27 items). | "An implementation shall accept the syntax and provide the functionality for an optional element only when support for that language element is claimed by the implementor" (§2023:A.4.1). |

The three texts that have the module describe one facility. Section 2.12 lists every difference found by comparing the three transcriptions
clause by clause; each edition is implemented by its own text and cited by its own clause numbers (2002: 13.8, 13.15, 13.16.n, 14.8.1,
14.8.10, 14.8.35; 2014: 13.9, 13.17, 13.18.n, 14.9.1, 14.9.10, 14.9.35; 2023: 13.9, 13.17, 13.18.n, 14.9.1, 14.9.11, 14.9.39). This
document cites 2023 unless an edition differs.

**The design claims the whole module at 2002, 2014 and 2023 in one step and nothing before it** (section 8): at 2002 a subset is no
claim ("that subset shall be identified as a standard extension", §2002:3.1.5), and A.4.1 admits an element's syntax only when its functionality is provided, so a half-built module stays declined.

**Not in scope.** No extension: no `ACCEPT identifier AT …` or `DISPLAY identifier AT …` on a data item, no `WITH` phrases, no `COLOR`,
`PROMPT`, `SIZE`, `NO-ECHO`, `UPDATE`, `TIME-OUT`, `CONTROL` or `AT yyxx`, no mouse, no windows. Section 9 puts the extension question to the owner.

## 2. The rule surface

### 2.1 Terms the design uses

- **Screen record**: a level-1 screen description entry and its subordinates. **Group** and **elementary screen item**: §2023:13.17.3 SR4,
  SR6. "A group screen item, unlike a group data item, is never treated as a single contiguous string of characters of a particular
  category" (§2023:9.2.1): a screen record is not storage and has no image.
- **Field**: one occurrence of an elementary screen item, in declaration order: "The order of fields is determined by the order of
  declaration of screen items in a screen description entry" (§2023:9.2.1).
- **Output item**: an item with FROM, USING or VALUE (§2023:13.18.25.4 GR1, §2023:13.18.61.4 GR1). **Input item**: one with TO or USING
  (§2023:13.18.56.4 GR1). An item with only BLANK, ERASE or BELL is neither (§2023:13.17.3 SR7 admits it).
- **Participates**: an item that is placed at a valid position; an item whose line or starting column is invalid "does not take part in
  the execution of the ACCEPT screen or DISPLAY screen statement" (§2023:13.18.14.4 GR19, §2023:13.18.35.4 GR14).

### 2.2 The section and the entry

| Rule | Source | Where decided |
|---|---|---|
| `SCREEN SECTION.` holds constant entries and screen description entries, in a program or function definition and in a factory or instance definition; never in a method or interface ("The screen section shall not be specified within an interface definition") | §2023:13.9.2, §2023:13.9.3 SR1 | grammar; binder (placement) |
| The entry-name is a screen-name or FILLER, directly after the level-number; "The remaining clauses may be specified in any order" | §2023:13.17.3 SR1, §2023:13.18.20 | grammar; binder |
| Level 1 to 49 ("Screen description entries shall have level-numbers 1 through 49"); no 66, 77 or 88. A group's 1 to 48 (SR3) follows, since its subordinate has a higher level-number. A record begins at level 1 and the members of a group have equal level-numbers | §2023:13.18.33.3 SR6, §2023:13.17.3 SR3 and SR5; §2023:8.5.1.3.2 | `LevelNumberPass` (COBOL1746) and the rule of every level-number hierarchy (COBOL2771): the screen entry has no code of its own for either. An entry at a refused level-number is not bound and leaves the entry before it as it was written |
| A group entry may write only: GLOBAL, LINE, COLUMN, BLANK SCREEN, the attribute clauses, SIGN, FULL, AUTO, SECURE, REQUIRED, OCCURS, USAGE | §2023:13.17.2 format 1 | binder (clause placement table) |
| An elementary entry adds BLANK LINE, ERASE, PICTURE, FROM, TO, USING, VALUE, BLANK WHEN ZERO, JUSTIFIED | §2023:13.17.2 format 2 | binder |
| Source and destination: one of `{FROM and/or TO}`, `USING`, `VALUE` | §2023:13.17.2 | binder |
| An elementary entry holds "at least one of the following": PICTURE with FROM, TO or USING; PICTURE with a numeric VALUE; a VALUE of an alphanumeric, boolean or national literal; BLANK; ERASE; BELL | §2023:13.17.3 SR7 | binder |
| "If the FULL clause is specified, the JUSTIFIED clause shall not be specified" (same entry; a group's FULL passes over a JUSTIFIED item, §2023:13.18.26.3 GR1) | §2023:13.17.3 SR8 | binder |
| "If the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not be specified" | §2023:13.17.3 SR9 | binder |
| PICTURE implied by a VALUE literal: X(n), 1(n) or N(n) of the literal's length. An entry with FROM, TO, USING, or a VALUE clause with a numeric or a zero-length literal has a written PICTURE: a BLANK, ERASE or BELL clause beside it is enough for SR7 and does not replace the PICTURE (COBOL9820) | §2023:13.17.3 SR10 | binder (`DataBinder.ImpliedPicture`, the existing rule) |
| USAGE: "In a screen description entry, only DISPLAY or NATIONAL may be specified" | §2023:13.18.60.3 SR17 | binder |
| VALUE is format 1, one literal, and "Literal-1 shall not be a figurative constant". Where a USAGE clause of the entry or of a group above it specifies the usage, the literal is an alphanumeric one for DISPLAY and a national one for NATIONAL: a numeric and a boolean literal are refused there. The one exception is NOTE 4's, the numeric literal of a numeric-edited item, which is COBOL-2023's. SR13 of the USAGE clause says "implied", not "specified", of the usage of an item with no USAGE clause, so such an item takes the literal of its category: a numeric literal with a PICTURE, or an alphanumeric, boolean or national literal with or without one (SR7 of the entry). The rules of every VALUE clause on class, range, sign and size hold here too | §2023:13.18.63.3 SR15, SR2 to SR7 and SR10; §2023:13.17.3 SR7; §2023:13.18.60.3 SR13 | binder (`ScreenSectionBinder`, SR15) and the one screen of VALUE literals (`ValueLiteralScreen`) |
| A constant-name stands wherever a clause has an integer or a literal: LINE, COLUMN, the colors, OCCURS, the PICTURE's repetition, VALUE, FROM, and the AT phrase of the statements ("constant-name-1 may be used anywhere that a format specifies a literal of the class and category of constant-name-1"). It meets the literal's rules: an integer of LINE, COLUMN or AT is "unsigned and nonzero" (a zero line or column number of §2023:13.18.35.4 GR14 and §2023:13.18.14.4 GR18 is the value of identifier-1), a color integer is 0 to 7 | §2023:13.10.3 SR2, §2023:13.10.4 GR1, §2023:5.5 rule 1 | the one reader of an integer constant-name (`IntegerOperandConstants`) and `IntegerOperandPass` (COBOL2386, COBOL7737), as for LINAGE and PERFORM TIMES |
| GLOBAL only on a level-1 entry with a screen-name ("the screen-name format of the entry-name clause shall be specified and level-number shall be 1"); "All data-names and screen-names subordinate to a global name are global names" | §2023:13.17.3 SR2, §2023:13.18.27.3 SR1, §2023:8.4.6.2.2 | binder; name table |
| A screen-name is referenced qualified by `IN`/`OF` screen-names, never subscripted | §2023:8.4.2.2.2 format 5 (qualified-screen-name) | name resolution |

### 2.3 The clauses

The effect column says when the clause acts: **D** during DISPLAY screen, **A** during ACCEPT screen. "Group" says how a clause written on a
group reaches its items; where the clause has no rule of its own, §2023:13.17.4 GR1 governs ("the clause that appears at the lowest level of
the hierarchy is the one that takes effect").

| Clause | Operands and syntax rules | Effect | Group |
|---|---|---|---|
| LINE (§2023:13.18.35 format 2) | `[PLUS\|+\|MINUS\|-] {identifier\|integer}`; identifier an "elementary unsigned integer data item" (§2023:13.18.35.3 SR12) of the file, working-storage, local-storage or linkage section; no PLUS or MINUS "for the first elementary item in a screen record" (SR13) | D A: section 2.4 | section 2.4 |
| COLUMN, COL (§2023:13.18.14 format 2) | same shape (SR12, SR13) | D A: section 2.4 | section 2.4 |
| BLANK LINE, BLANK SCREEN (§2023:13.18.7) | group: SCREEN only | D: before the item's data, clear the item's whole line (GR1), or "the screen is cleared and the cursor is placed at line 1, column 1" (GR2); with a color clause in the hierarchy BLANK SCREEN sets the screen's default colors "until the same combination is encountered" (GR3, GR4). A: "ignored during all phases" (GR5) | the entry that writes it, when the statement names that entry or one above it. A group's clause acts once in a statement, before the first participating field of the group is drawn. A statement that names an entry below the group does not run the group's clause: it references the named entry's items (§2023:14.9.11.4 GR13), and §2023:13.18.7.3 has no rule that carries a group's BLANK to its items, as BELL and the color clauses have. The color of a BLANK SCREEN is the one its whole hierarchy gives it (GR3, GR4), above the named entry too |
| ERASE (§2023:13.18.21) | `EOL` = `END OF LINE`, `EOS` = `END OF SCREEN` (SR1, SR2) | D: clear from the item's coordinates to the end of the line or screen before its data (GR1). A: ignored (GR2) | the item that writes it, for each of its fields; a group does not write it (§2023:13.17.2 format 1) |
| BELL (§2023:13.18.6) | none | D: "The audio tone sounds once at the start of the execution of the DISPLAY screen statement regardless of how many entries specify the clause" (GR1) | each elementary item (GR2) |
| BLINK, UNDERLINE, REVERSE-VIDEO (§2023:13.18.9, 13.18.59, 13.18.48) | none | D A: the attribute of every character of the item | each elementary item |
| HIGHLIGHT, LOWLIGHT (§2023:13.18.30, 13.18.36) | one of the two | D A: highest or lowest intensity of the foreground color | each elementary item; when both stand in the hierarchy the lowest level wins (§2023:13.17.4 GR2) |
| FOREGROUND-COLOR, BACKGROUND-COLOR (§2023:13.18.23, 13.18.4) | `{identifier\|integer}`; identifier "an unsigned integer data item" (SR1); "Integer-1 shall have a value in the range of 0 to 7" (SR2) | D A: color numbers of §2023:9.2.7; unspecified or out of range at run time, "the background color is implementor-defined" (§2023:13.18.4.4 GR4) | each elementary item (GR3) |
| PICTURE (§2023:13.18.40) | any category a DISPLAY or NATIONAL item may have | D: "subject to any editing implied in the character-string" (§2023:14.9.11.4 GR13). A: the keyed data "shall be consistent with the PICTURE clause" (§2023:14.9.1.4 GR20) | not on a group |
| FROM (§2023:13.18.25) | identifier or literal; the identifier "defined in the file, working-storage, local-storage, or linkage section" (§2023:13.18.25.3 SR1), so no screen item, no item of the report section and none of the communication section; a legal MOVE sender for the item's PICTURE (SR2); no variable-length group (SR4); no zero-length literal (SR5) | makes the item an output item (GR1) | not on a group |
| TO (§2023:13.18.56) | identifier of the same four sections (SR2), a legal MOVE receiver for the item's PICTURE (SR1) | makes the item an input item; acts only in ACCEPT (GR2) | not on a group |
| USING (§2023:13.18.61) | identifier of the same four sections (SR3), legal both ways (SR1, SR2) | "equivalent to specifying both the TO and FROM clauses, each specifying the same identifier" (§2023:13.18.61.4 GR1) | not on a group |
| VALUE (§2023:13.18.63) | literal (section 2.2) | "the value of the screen item that is displayed on the screen" (§2023:13.18.63.4 GR10) in both statements | not on a group |
| BLANK WHEN ZERO, JUSTIFIED, SIGN (§2023:13.18.8, 13.18.32, 13.18.52) | as for a data item of the same PICTURE | the item's own description: they shape the MOVE into the item | SIGN: lowest level |
| AUTO (§2023:13.18.3) | none | A: after data enters the last character of the field the cursor moves to the next input field (GR4); with no next field, "successful completion with normal termination" (GR5) | each input item (GR1) |
| FULL (§2023:13.18.26) | none | A: rejects "the normal termination key unless that clause is satisfied" (§2023:13.18.26.3 GR3), only for a field the cursor entered (GR2), never for a function key (GR5) | each input item "that does not have the JUSTIFIED clause specified" (GR1) |
| REQUIRED (§2023:13.18.47) | none | A: rejects "the terminator keystroke and any other cursor-moving keystrokes that would cause the cursor to move to another screen item" (GR3), only after the cursor entered the field (GR2), never for a function key (GR5) | each input item (GR7) |
| SECURE (§2023:13.18.50) | none | A: "any data keyed by the terminal operator will not be displayed" (§2023:13.18.50.3 GR3); for an item that is also an output item the screen location's contents "remain unchanged and are unchangeable by the terminal operator" (GR3) | each input item (GR1) |
| OCCURS (§2023:13.18.38) | `OCCURS integer TIMES` only (SR11) | section 2.6 | never inherited (§2023:13.17.4 GR1 excludes it) |
| USAGE (§2023:13.18.60) | DISPLAY or NATIONAL (SR17) | the item's representation | as a data group's USAGE |

FULL and REQUIRED test the field's content by category (§2023:13.18.26.3 GR3, §2023:13.18.47.3 GR3), and the content a FROM or USING source
put there counts (GR4 of each). FULL with REQUIRED "requires that the field be entirely filled" before the terminator acts
(§2023:13.18.26.3 GR6).

### 2.4 Position

Derived from §2023:13.18.14.4 GR13 to GR19, §2023:13.18.35.4 GR10 to GR14, §2023:14.9.1.4 GR15 to GR17 and §2023:14.9.11.4 GR14 to GR16.

1. The statement's `AT LINE … COLUMN …` phrase places the screen record: "Each subordinate elementary screen item is located relative to
   the start of the containing screen record" (§2023:14.9.11.4 GR14); line 1 and column 1 when a phrase is absent. The operands "are evaluated
   once at the start of execution of the statement" (§2023:14.9.1.4 GR15). The record's place is the same whether the statement names the
   whole record or one item of it (§2023:13.18.35.4 GR10), so for a statement on a subordinate item the walk still begins at the
   start of the record. It ends at the last field of the named item, in every occurrence of the entries above it with OCCURS (a
   screen-name takes no subscript). The entries before the named item give the running position and nothing else: the statement does
   not reference them (§2023:14.9.11.4 GR13, §2023:14.9.1.4 GR22), so their own positions set no condition, and an identifier operand
   is read only when the position of a field of the statement counts from it, that is, up to the last absolute clause before the
   field (rules 2 and 3). An item with TO alone is an item of ACCEPT, so its position sets no condition in a DISPLAY, unless its
   BLANK, ERASE or BELL clause acts there.
2. A running position walks the record's elementary items in declaration order. An absolute clause is "relative to the start of the screen
   record" (§2023:13.18.35.4 GR11) or
   "relative to the first column of the screen record" (§2023:13.18.14.4 GR14). A PLUS or MINUS clause is
   "relative to the end of the preceding screen item in the same screen record" (GR12; §2023:13.18.14.4 GR15, where `COLUMN PLUS 1` "starts
   immediately following the preceding screen item").
3. Defaults: no LINE, "the line of that previous item is assumed", or line 1 for the first item (§2023:13.18.35.4 GR13). LINE without COLUMN:
   "A setting of COLUMN 1 is assumed" (§2023:13.18.14.4 GR16). Neither: "the line of that previous item and COLUMN PLUS 1" (GR17), or line 1
   column 1 for the first.
4. Validity, tested against the terminal's size at the start of the statement:
   - line zero or beyond the last line: EC-SCREEN-LINE-NUMBER and the item does not participate (§2023:13.18.35.4 GR14);
   - column zero: EC-SCREEN-STARTING-COLUMN and "the results are as if 1 were specified for the column number" (§2023:13.18.14.4 GR18);
   - starting column beyond the last column: EC-SCREEN-STARTING-COLUMN and the item does not participate (GR19). The rule is about "the
     first character of the screen item", so an item with no character positions (BLANK, ERASE or BELL alone, §2023:13.17.3 SR7)
     participates at any column: after a field that ends in the last column its clause acts all the same;
   - the item runs past the end of the line: "the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the field is truncated
     at the end of the line" (GR19).

   A line or column number is a number of the screen record (rule 2); the terminal's line is the record's start plus the number minus 1,
   and the same for the column. The line test and the starting-column test are made for every elementary item, each on its own, so one
   item can set both conditions; the truncation test is made only for an item that participates. An item that does not participate is
   still the preceding item of the next one: the running position takes its line and its last column. Row U11 covers a number below 1
   that a MINUS phrase or the record's start gives.
5. Overlap of two participating items: EC-SCREEN-FIELD-OVERLAP (§2023:14.9.11.4 GR13 for the output items of DISPLAY, §2023:14.9.1.4 GR22 for
   the input items of ACCEPT). The later item is shown over the earlier (the NOTE of §2023:14.9.11.4 GR13).

A group's LINE or COLUMN clause has no rule of its own beyond §2023:13.18.35.4 GR10 ("establishes the starting coordinates for a screen item
within a screen record") and §2023:13.17.4 GR1. The design's reading is row U1 of section 2.14.

### 2.5 Control between groups and items

There is no clause that passes control; a group shapes its items in exactly three ways, all resolved at compile time:

- a clause the group may write reaches each elementary item that the clause's own rule names (the "Group" column of section 2.3);
- the nearest level wins (§2023:13.17.4 GR1), and HIGHLIGHT against LOWLIGHT is decided by level (§2023:13.17.4 GR2);
- the group is the unit a statement names: `ACCEPT`, `DISPLAY` and `SET … ATTRIBUTE` on a group act on the fields of every elementary item
  in it, in declaration order.

`SET … ATTRIBUTE` changes the settings "of the screen item referenced by screen-name-1" and "The latest settings of the attributes are used
when screen-name-1 is referenced" (§2023:14.9.39.4 GR11). The design reads a SET on a group as a change of the group's own setting, which
its items then inherit by the rule above; an item whose own entry writes the attribute keeps its own (row U2).

### 2.6 OCCURS

- Format 1 "without any optional phrases" (§2023:13.18.38.3 SR11); at most two dimensions (SR12).
- When the entry or a subordinate has FROM, TO or USING, the entry "shall be part of a table with the same number of dimensions and number
  of occurrences in each dimension as the identifier representing the receiving or sending operand" (SR13), that identifier is written
  "without the subscripting normally required" (§2023:13.18.25.3 SR3) and is not under OCCURS DEPENDING (SR13).
- An OCCURS entry's COLUMN or LINE clause must be relative, unless the other one is (SR14, SR15).
- Each occurrence is a field. Its position repeats the entry's clauses: "each occurrence behaves as though it had the same COLUMN clause
  specified" (§2023:13.18.38.4 GR6 a to d).
- Transfer is element by element: "the data values for corresponding table elements are moved from the data table element to the screen
  table element or from the screen table element to the data table element" (GR5).
- A field names its table element by occurrence numbers: one for each entry of its hierarchy that writes OCCURS, the outermost first,
  each from 1. `OCCURS 1 TIMES` is a dimension like any other. The layout says 0 for an entry that writes no OCCURS clause
  (`ScreenFieldSpec.Occurs`), so a number is never guessed from the integer.

### 2.7 The SPECIAL-NAMES clauses

`CURSOR IS data-name-1` and `CRT STATUS IS data-name-2` (§2023:12.3.7). Data-name-1 is a 6-digit unsigned integer of usage display or a
group of two 3-digit ones; data-name-2 is a 4-character alphanumeric item; both in working-storage or local-storage, and GLOBAL when the
program contains programs (§2023:12.3.7.3 SR29, SR30, SR4). In a class definition they are written in the factory or instance definition
only (SR1, SR2). Data-name-1 "specifies the position of the cursor at the beginning of the execution of an ACCEPT screen statement"
(§2023:12.3.7.4 GR15).

- **CRT status** (§2023:9.2.3), set by every ACCEPT screen "prior to the execution of any imperative statement associated with any ON
  EXCEPTION or NOT ON EXCEPTION clauses": `0000` normal termination (the enter key, or AUTO on the last field); `1xxx` a function key, xxx
  its number; `2xxx` a context-dependent function key; `8000` "no input screen item was located at a valid screen position"; `8001`
  "inconsistent data was entered into a screen item and allowed to remain there"; `9xxx` "An implementor-defined condition exists. The
  numeric value xxx is defined by the implementor".
- **Cursor locator** (§2023:9.2.5): line then column, three digits each. Read at the start of the ACCEPT to place the cursor; "If the cursor
  locator does not indicate a position within an input field, the cursor shall be positioned as if the CURSOR clause had not been
  specified" (§2023:14.9.1.4 GR18). Written before the exception phrases run: "It shall be updated to give the line and column position of
  the cursor when the ACCEPT terminates" (GR23). After an unsuccessful ACCEPT "the value of the cursor locator is undefined" (§2023:9.2.5).

### 2.8 ACCEPT screen (§2023:14.9.1 format 3)

`ACCEPT screen-name [AT LINE … COLUMN …] [ON EXCEPTION …] [NOT ON EXCEPTION …] [END-ACCEPT]`. The LINE and COLUMN operands are "unsigned
integer data items" or integers (SR5). The identifier has any format of an identifier (§2023:8.4.3.1.3 SR1): a function-identifier, of
which the integer form of ABS alone among the intrinsic functions (§2023:8.4.3.2.3 SR11 and SR12), a method's or a property's result, a
counter register. The operands of the screen description entry are items of the four sections, never temporary ones. A group operand that holds output items must hold an input item ("only if the group also contains
screen items with TO or USING clauses", SR4). The steps, in the order the general rules fix:

1. Evaluate the position operands; place the record (section 2.4).
2. Give every field its initial value: the FROM or USING identifier, the FROM or VALUE literal, and for a field with none "the initial
   value is as if a MOVE statement were executed with the screen item as the receiving field" from spaces or zeros by category (GR13).
3. Show the fields with their attributes (GR19). BLANK and ERASE do nothing here.
4. Place the cursor at the first input field, or where the cursor locator says (GR18).
5. The operator edits. Keyed data "shall be consistent with the PICTURE clause"; a numeric item's "shall be acceptable as an argument to
   the NUMVAL function", a numeric-edited item's to NUMVAL-C (GR20). "It is implementor-defined when the entered data is verified" and what
   inconsistent data does (GR20; rows I2 and I3).
6. On a terminator or function key, transfer each participating input field to its TO or USING item: a numeric item by
   `COMPUTE receiving-field = FUNCTION NUMVAL (screen-item)`, a numeric-edited one by NUMVAL-C, any other by MOVE (GR22). The argument of
   NUMVAL and NUMVAL-C is the characters in the field (below), and NUMVAL-C looks for the currency string of the item's own PICTURE
   (row U14). The receiving field of a COMPUTE is numeric or numeric-edited (§2023:14.9.8.3 SR1); for a TO or USING operand of another
   category the COMPUTE stores into an item of the screen item's own description and a MOVE takes that item to the operand. Fields with
   inconsistent data stay behind: "but the fields with inconsistent data are not transferred" (GR21). The COMPUTE is part of the ACCEPT,
   so the checking of the ACCEPT's line decides its size error: where EC-SIZE-TRUNCATION is checked, a value that does not fit the
   receiving item leaves that item unchanged and the condition exists (§2023:14.7.5; row U13); elsewhere the COMPUTE stores what a
   COMPUTE without that checking stores.
7. Set the CRT status and the cursor locator (GR23).
8. Select the phrase (GR24, GR25): normal termination runs NOT ON EXCEPTION; an unsuccessful completion, a function key, or an EC-SCREEN
   condition that exists runs ON EXCEPTION, or without the phrase the PERFORM's WHEN phrase (2023 only), a USE declarative, or nothing.
   EC-DATA-INCOMPATIBLE with no handler is the one fatal case of general rule 25 (GR25 c 1). The size error of step 6 is no case of
   general rule 25: it is fatal by §2023:14.7.5, no phrase takes it, and when a procedure resumes after it neither phrase runs.

**What NUMVAL is applied to.** The argument is the characters the field holds on the device, not a storage form of the screen item.
Two texts decide it, alike in the three editions:

- "If the screen item is numeric, the entered data shall be acceptable as an argument to the NUMVAL function." (§2023:14.9.1.4 GR20,
  §2014:14.9.1.3 GR20, §2002:14.8.1.3 GR20). The rule names the entered data as the argument.
- "Argument-1 shall be an alphanumeric or national literal or an alphanumeric or national data item whose content has one of the following two formats"
  (§2023:15.67.3 AR1, §2014:15.62.2 AR1, §2002:15.54.2 AR1). An item of class numeric is not such an argument, and the two formats have a
  written decimal separator and a written sign, which the standard data format of `9(3)V99` or `S9(3)` does not.

So an operator who keys `12.5` or `-3` transfers 12.5 or -3 to the receiving item, whatever the PICTURE's assumed point or sign position.
With DECIMAL-POINT IS COMMA the separator in the field is the comma: "the character comma shall be used in argument-1 instead of the character period to represent the decimal separator"
(§2023:15.67.3 AR5, §2014:15.62.2 AR5, §2002:15.54.2 AR3); `12,5` is then 12.5 and `12.5` is inconsistent data.

That leaves two things the text keeps apart, and the design keeps apart:

- **The item's value.** FROM, USING and VALUE give it by MOVE: "the initial value is as if a MOVE statement were executed with the screen item as the receiving field"
  (§2023:14.9.1.4 GR13). For `9(3)V99` it is a number with two decimal places, aligned and truncated as MOVE aligns and truncates.
- **The field's characters.** How a value appears on the device is the implementor's: "Any conversion of data required between the hardware device and the data items referenced in screen-name-1 is defined by the implementor."
  (§2023:14.9.1.4 GR14). Row I4 of section 2.14 defines it: a numeric item is shown in the form NUMVAL reads.

**A field the operator did not change.** No data was entered in it, so GR20 tests nothing, and the transfer gives the receiving item the
value the item was given by its MOVE, exactly: an untouched USING field `9(3)V99` holding 123.45 returns 123.45, and an untouched `S9(3)`
holding -7 returns -7. This is the same rule, not a second one: the argument of NUMVAL for an untouched field is the item's whole device
form (row I4), which NUMVAL reads back to the value it was made from. It holds even when the field's columns cannot show that form. The
standard does not say what an untouched field transfers beyond GR22 itself; this is the design's reading of GR14 and GR22 together.

**Rejected reading: NUMVAL over the item's standard data format.** Taking `screen-item` in GR22 as the stored characters of a numeric item
makes the argument `12345` for 123.45 in `9(3)V99`, so every transfer loses the scale, and gives a signed item without SIGN SEPARATE an
operational sign that is not one of the two formats. It contradicts GR20, which names the entered data, and AR1, which excludes a numeric
item; and it would make an untouched USING field change its data item.

### 2.9 DISPLAY screen (§2023:14.9.11 format 2)

`DISPLAY screen-name [AT LINE … COLUMN …] [ON EXCEPTION …] [NOT ON EXCEPTION …] [END-DISPLAY]`. Place the record; sound the bell once if
any participating item has BELL; then, "in the order that the screen items are specified within screen-name-1" (GR13), for each
participating item apply BLANK, then ERASE, then MOVE the FROM or USING item or the FROM or VALUE literal into the item and show it with
its attributes. An input-only item is not shown. "During execution of a DISPLAY screen statement, the position and visibility of the cursor
is undefined" (§2023:9.2.4). The statement is unsuccessful exactly when one of the four EC-SCREEN conditions exists, and only then: "upon
completion, the execution of the DISPLAY statement is considered unsuccessful" (GR19), so everything is drawn first.

### 2.10 Exception conditions

EC-SCREEN-FIELD-OVERLAP, EC-SCREEN-ITEM-TRUNCATED, EC-SCREEN-LINE-NUMBER and EC-SCREEN-STARTING-COLUMN are nonfatal; the fatality of
EC-SCREEN-IMP is the implementor's (§2023:14.6.13.1.6), and it is nonfatal too (`ExceptionCatalog.ScreenImplementor`, DOC-A.1-100): the
statements' own rules continue at the end of the statement when no phrase and no procedure takes an EC-SCREEN condition (§2023:14.9.1.4
GR25 c 2, §2023:14.9.11.4 GR18 c), which a fatal condition would not. Two facts fix the lowering:

- A condition exists only under checking: "it is raised only if checking for that exception condition is enabled"
  (§2023:14.6.13.1.1). With checking off, "execution continues as if the exception did not occur unless there are one or more specific rules
  about special action to be taken" (§2023:14.6.13.1.4). The placement results of section 2.4 (not participating, column 1, truncation) are
  such rules and hold with checking off; the unsuccessful completion of DISPLAY does not.
- The CRT status does not depend on checking: `8000` follows from which items participate, a function key is no exception condition, and
  both run ON EXCEPTION by §2023:14.9.1.4 GR25 whatever TURN says.

The names are also written in TURN, USE, RAISE, the RAISING phrases and (2023) PERFORM … WHEN; those sites are `EcNameResolution`'s.

### 2.11 Initial state and the INITIALIZE clause of OPTIONS

"The attributes of screen items are set as specified in the screen description entry" when a runtime element enters its initial state
(§2023:14.6.2.3.2); that undoes every SET ATTRIBUTE. Between two initial states the attributes are in the last-used state: "screen item
attributes in a source element that is not an initial program are treated as static items", and "screen item attributes in an initial
program are treated as initial items" (§2023:8.6.4). The settings of a record therefore live exactly as long as the static data items
of the source element that declares it, by the mechanism that holds those items (section 3.4):

| Source element | Its static data items | The record's attribute settings | Initial state |
|---|---|---|---|
| program, neither recursive nor initial | fields of the one instance the run unit keeps | the engine's own, in that instance | a new instance: the first CALL, the first CALL after CANCEL or after an activation of an initial container |
| initial program | fields of the instance of one activation | the engine's own, in that instance | every activation |
| recursive program, function | fields of the unit's static storage object, one for the run unit and every activation | its field `__SCR_n_Attributes`, which the engine of each activation reads | a new object with the run unit; `__Reset`: CANCEL |
| factory, object | fields of the object | the engine's own, in the object | a new object (§2023:14.6.2.4) |

A GLOBAL record is one engine of the program that declares it, so the program and the programs it contains set and show one set of
attributes. A recursive program is not contained in an initial one (§2023:11.10.3 SR6), so the third row has no initial container.
A screen item's content is given anew by every statement (section 2.8 step 2,
section 2.9), so no rule can observe a content that outlives a statement, and `INITIALIZE SCREEN SECTION TO …` ("all data items in the
screen section are initialized as indicated in the rules for initial state", §2023:11.9.10.4 GR3; implied by ALL, GR1) has no observable
effect. The design accepts the clause and stores nothing for it (row U3). The clause is COBOL-2023's.

### 2.12 What differs between the editions

Found by comparing the sections of the three transcriptions rule by rule; every rule not listed has the same words apart from spelling.

| Difference | 2002 | 2014 | 2023 |
|---|---|---|---|
| Status of the module | processor-dependent (§2002:B.3 item 1) | optional (§2014:A.4.1) | optional (§2023:A.4.2) |
| SET format 6 in the module's list | not listed (declared with the facility it pertains to) | item 23 | item 24 |
| SECURE clause in the module's list | not applicable | not listed (reachable only from a listed entry) | item 23 |
| PICTURE implied by VALUE | a general rule, any literal (§2002:13.15.3 GR3) | a syntax rule, "that is not a zero-length literal" (§2014:13.17.2 SR10) | as 2014 |
| FROM, TO, USING: "Identifier-1 shall not reference a variable-length group" | absent | present (§2014:13.18.25.2 SR4) | present |
| FROM: "Literal-1 shall not be a zero-length literal" | absent | present (§2014:13.18.25.2 SR5) | present |
| Rule numbers of OCCURS (SR10 to SR14 against SR11 to SR15), VALUE, USAGE, DISPLAY (GR12 to GR18 against GR13 to GR19) | own | own | own |
| No ON EXCEPTION phrase: who handles | "and an applicable Declarative exists" (§2002:14.8.1.3 GR25) | as 2002 | the WHEN phrase of an exception-checking PERFORM, then the declarative (§2023:14.9.11.4 GR18) |
| EC-SCREEN names in PERFORM … WHEN | no such phrase | no such phrase | listed (§2023:A.4.2 item 10) |
| "Data items in the screen section are initialized as indicated in" the INITIALIZE clause | absent | absent | §2023:13.9.4 GR1, §2023:11.9.10 |
| CRT status values | the same values under a different introduction | as 2002 | §2023:9.2.3 |

### 2.13 Compile-time warnings the rules justify

These are new diagnostics of the facility, each a warning because the program is legal and its run-time result is the standard's:

- **Overlap known at compile time.** The condition belongs to a statement: "If two or more of these elementary screen items overlap, the
  EC-SCREEN-FIELD-OVERLAP exception condition is set to exist" speaks of the items the DISPLAY or ACCEPT references, those subordinate to
  its screen-name-1 (§2023:14.9.11.4 GR13, §2023:14.9.1.4 GR22). Two messages at one position, each shown by a statement that names it, are
  legal and common, so the record alone draws no warning. When every LINE and COLUMN operand the positions of an entry count from is an
  integer they are constant, and a DISPLAY that names an entry holding two overlapping output items, or an ACCEPT that names one holding two
  overlapping input items, sets the condition each time it runs: the warning (COBOL9795) is given at that statement.
  A record with a refused entry draws none, since the refusal leaves positions the program did not write.
- **A numeric item whose field cannot show all its values.** The device form of a numeric item (row I4) writes the decimal separator and a
  minus sign, and the field has only the character positions of the PICTURE. An item whose PICTURE has decimal places after an assumed
  point, a `P`, or a sign without `SIGN … SEPARATE` therefore has values the field shows as asterisks. No value is lost (section 2.8); the
  warning names the PICTURE and suggests a numeric-edited PICTURE, SIGN SEPARATE or more integer positions (section 11, item L2).
- **A color operand out of range** is an error for an integer (§2023:13.18.4.3 SR2) and a run-time fact for an identifier.

### 2.14 Implementor-defined and undefined elements

Annex A.1 "apply for all supported optional language elements" (§2023:A.4.1), so each **I** row becomes a row of `docs/conformance/7/`
when the module is claimed. **U** rows are elements the text leaves undefined or does not state. "GnuCOBOL" and "Micro Focus" columns are
practice recalled, not measured for this design, unless a GnuCOBOL record is named; phase 0 of section 8 measures them before a choice is fixed.

| # | Element | Source | Proposed choice | Why; practice considered |
|---|---|---|---|---|
| I1 | Result of the transfer when input items overlap | §2023:A.1 item 3; §2023:14.9.1.4 GR22 | Each field keeps its own content; every participating input field is transferred, in declaration order. The screen shows the later field over the earlier. | Fields are separate buffers in the model, so no content is lost. GnuCOBOL raises no condition at all (conformance-suite/gnucobol PB9085). |
| I2 | When entered data is verified | §2023:A.1 item 4; §2023:14.9.1.4 GR20 | When the cursor is about to leave the field, and at a terminator or function key. | The earliest point at which a partial entry (`-`, `1.`) is complete. |
| I3 | Behavior for inconsistent data | §2023:A.1 item 4; §2023:14.9.1.4 GR20 | With a keyboard, the key is refused (bell, the cursor stays) "until consistent data is entered". When the input ends with inconsistent data in a field (a scripted or redirected input), the data remains: EC-DATA-INCOMPATIBLE, CRT status 8001, the consistent fields transferred (GR21). | The operator is never sent back to the program with a field it cannot use; 8001 keeps its meaning for the one case where nobody can correct. |
| I4 | Conversion between the device and the screen items | §2023:A.1 item 1; §2023:14.9.1.4 GR14 | In the UTF-16 repertoire of `docs/conformance/7/DOC-A.1-1.md`. **To the device:** a numeric item appears as a NUMVAL argument: its digits, the program's decimal separator before the decimal places when the PICTURE has any, a leading `-` when the value is negative (wherever the PICTURE and SIGN clause put the sign), right-aligned in the field's character positions; leading zeros of the integer part are dropped only as far as the form needs to fit, and a form that still does not fit shows asterisks in every position. Every other item appears as its own characters, a numeric-edited item as the edited characters of its MOVE. **From the device:** the field's characters are the entered data (NUMVAL, NUMVAL-C or MOVE, section 2.8); a field the operator did not change stands for the whole device form of its value, which for a numeric-edited item is the numeric form of its de-edited value. | An unsigned integer item, the common case, appears exactly as its digits. The form is the one the transfer reads, so what the operator sees is what is transferred. Asterisks are refused by NUMVAL, so a value the field cannot show is never read back wrongly. |
| I5 | Background and foreground color when unspecified or out of range | §2023:A.1 items 11 and 83 | The screen's default color: the one the last `BLANK SCREEN` with a color clause established (§2023:13.18.7.3 GR3, GR4), else the terminal's own default (SGR 49, SGR 39). | The terminal's default is the only color known to be readable. |
| I6 | Monochrome terminal: mapping of colors | §2023:A.1 item 27; §2023:9.2.7 | Colors are omitted, not mapped; the other attributes stay. A terminal is monochrome when `NO_COLOR` is set or `TERM` is `dumb`. | Any mapping onto HIGHLIGHT or REVERSE would change attributes the program chose. |
| I7 | CRT status 9xxx | §2023:A.1 item 41; §2023:9.2.3 | `9001`: the ACCEPT had no keyboard, or its input ended before a terminator. `9002`: the terminal does not show the screen: it could not be put in screen mode, or its device failed while the statement showed the screen (a closed pipe, a console that is gone); nothing is transferred. Both set EC-SCREEN-IMP under checking. A DISPLAY of a screen on such a terminal draws on the virtual screen, shows nothing and has EC-SCREEN-IMP among its conditions. | Two conditions a program can act on; GnuCOBOL reports an empty input as 8001 (conformance-suite/gnucobol PB9084), which the standard reserves for inconsistent data. |
| I8 | Keys that move the cursor | §2023:A.1 item 45; §2023:9.2.4 | Section 4.4, the key table. | xterm and Windows consoles deliver these keys alike (section 11, M2, M3). |
| I9 | Function keys: numbers, context-dependent keys, enabling | §2023:A.1 item 91; §2023:9.2.2 | F1 to F24 give 1001 to 1024. Context-dependent: Page Up 2001, Page Down 2002, Escape 2005. All are always enabled; there is no method to disable. | GnuCOBOL's numbers for the same keys (recalled), so a program moved from it reads the same status; the standard asks for "the method, if one exists, for enabling and disabling function keys". |
| I10 | SECURE: does the cursor move | §2023:A.1 item 172; §2023:13.18.50.3 GR4 | Yes; nothing is drawn in the field. | The operator sees how much is typed without seeing what. |
| I11 | Column of a national character | §2023:A.1 item 199; §2023:9.2.1 | One character position (one UTF-16 code unit) of a screen item is one column, for usage display and national alike. On a device a character of East Asian width W or F takes two cells; each field is drawn at its own column and clipped to its column count (section 5.6). A character outside the basic plane is a surrogate pair and so has two character positions; the editor takes it as the one character it is (section 4.4). | The repertoires are one (`DOC-A.1-33`); NOTE 3 of §2023:13.18.14.4 expects it: "Columns might not line up on a screen". |
| I12 | Number of lines and columns of the terminal | §2023:13.18.35.4 GR14, §2023:13.18.14.4 GR19 (not in A.1) | The window's size at the start of the statement; 24 by 80, or `WISEOWL_COBOL_TERMINAL_SIZE`, when there is no screen device. | Section 5.5. |
| I13 | The implementor's standard display device while a screen is shown | §2023:A.1 item 59; §2023:14.9.11.4 GR8 | The same terminal; a device DISPLAY writes at the terminal's cursor and scrolls at the last line (section 5.4). | One device, one cursor; a terminal over a writer that is not standard output is another device. GnuCOBOL writes each operand at column 1 (conformance-suite/gnucobol PB9086). |
| U1 | A group's LINE or COLUMN clause | not stated beyond §2023:13.18.35.4 GR10, §2023:13.17.4 GR1 | The group's clause sets the running position once, where the group begins; the group's first elementary item that writes neither clause starts there, and later items follow rule 3 of section 2.4. | Read as inherited by every item, `01 G LINE 5.` would put every item without a COLUMN at column 1 (§2023:13.18.14.4 GR16). Section 11, L1. |
| U2 | SET ATTRIBUTE on a group whose item writes the attribute | not stated | The item's own clause wins (§2023:13.17.4 GR1). | The one hierarchy rule. |
| U3 | Content of a screen item between statements; INITIALIZE SCREEN | §2023:A.2 GR19 names the screen section | No content is kept (section 2.11). | Nothing can observe it. |
| U4 | Cursor during DISPLAY screen | §2023:A.2 item 7 | Hidden while drawing; left after the last character drawn. | Section 5.4 needs a defined cursor for a following device DISPLAY. |
| U5 | Cursor locator after an unsuccessful ACCEPT | §2023:A.2 item 8 | Stored as the cursor stood; for 8000 and 9xxx it is not stored. | |
| U6 | Cursor locator beyond line or column 999 | §2023:A.2 item 9 | Not stored. | |
| U7 | Which condition EXCEPTION-STATUS reports when several exist in one statement | not stated | EC-SIZE-TRUNCATION when it is one of them; else EC-DATA-INCOMPATIBLE when it is one of them; else the first detected in declaration order of the items, placement conditions before overlap. | Deterministic and names the first item to repair. The two fatal conditions come first so that a nonfatal EC-SCREEN condition does not stand in the place of one. EC-SIZE-TRUNCATION is the first of the two because no phrase of the ACCEPT takes it (§2023:14.7.5, §2023:14.6.13.1.3 item 1), while an ON EXCEPTION phrase takes the unsuccessful completion that inconsistent data makes: behind EC-DATA-INCOMPATIBLE the phrase would run and the size error would be lost. EC-DATA-INCOMPATIBLE comes before the EC-SCREEN conditions because its existence alone makes an ACCEPT with no exception phrase and no procedure end as a fatal condition (§2023:14.9.1.4 GR25 c 1). |
| U8 | An input item truncated at the end of the line | not stated beyond §2023:13.18.14.4 GR19 | Only the visible positions can be keyed; the rest keeps its initial value and the whole field is transferred. A character of two positions that the end of the line cuts (row I11) shows a space in its one visible position and belongs to the rest: half a character is neither shown nor keyed. | The transfer rule has no partial form. |
| U9 | A key at the last position of a field without AUTO | not stated | The character replaces the last position and the cursor stays. | No rule moves the cursor without AUTO. |
| U10 | Size of the terminal changing during a statement | not stated | The placement of the statement stands; the screen is redrawn clipped to the new size. | Operands are "evaluated once at the start of execution". |
| U11 | A line or column number below 1 that is not a written zero: a MINUS phrase that reaches before the record's first line or column, or a record that the statement starts at line or column 0 | not stated beyond §2023:13.18.35.4 GR14, §2023:13.18.14.4 GR18 | As the zero of the same rule: a line below 1 sets EC-SCREEN-LINE-NUMBER and the item does not participate; a column below 1 sets EC-SCREEN-STARTING-COLUMN and the column is 1. | One rule for every number that is not a position. |
| U12 | SET ATTRIBUTE of HIGHLIGHT or LOWLIGHT for an entry whose own setting is the other | one statement cannot name both: "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement" (§2023:14.9.39.3 SR16); from one statement to the next not stated beyond §2023:14.9.39.4 GR11, §2023:13.17.4 GR2 | Turning one intensity on turns the entry's other intensity off, whether a clause or an earlier SET statement gave it, so an entry never has both on; between the levels of a hierarchy §2023:13.17.4 GR2 decides as for the clauses. The compiler diagnoses a statement that names both, and the engine refuses such a setting (an `ArgumentException`), because no rule gives it a result. | An entry has one intensity (§2023:13.17.2 admits one of the two clauses), and "The latest settings of the attributes are used". |
| U13 | A size error of the COMPUTE that transfers a numeric or numeric-edited field: the receiving items, the CRT status and the phrase | not stated: §2023:14.9.1.4 GR22 writes the COMPUTE without a SIZE ERROR phrase, §2023:14.7.5 sets EC-SIZE-TRUNCATION to exist under checking and sends it to §2023:14.6.13.1.3, and no rule of the ACCEPT names it | Under EC-SIZE-TRUNCATION checking the receiving item of that field is unchanged and every other field is transferred, as a field with inconsistent data stays behind (GR21). The CRT status and the cursor locator are stored as the key left them; a size error does not change the status. Then the statement raises EC-SIZE-TRUNCATION, before any other condition of the statement (row U7), as the fatal condition it is: the WHEN phrase of a PERFORM (2023), a USE declarative, propagation, or the end of the run unit. Neither ON EXCEPTION nor NOT ON EXCEPTION is executed. Without checking the receiving item holds what a COMPUTE without the phrase stores (`docs/conformance/7/DOC-A.1-70.md`) and the statement completes. | GR25 gives ON EXCEPTION an unsuccessful completion, a function key and an EC-SCREEN condition, so the rules of the ACCEPT do not give the phrase a size error (§2023:14.6.13.1.3 item 1). A procedure that resumes finds the status and the cursor of this ACCEPT and the rest of the form transferred. The transfer runs in the record's `Store` method, outside the statement: `ScreenStore.Checked` is the same COMPUTE with the size error taken by an ON SIZE ERROR phrase, which the method runs when the ACCEPT that called the engine has the checking, and the method answers the condition to the engine. |
| U14 | The currency string NUMVAL-C looks for in a numeric-edited field | GR22 b writes NUMVAL-C without argument-2, where the function looks for the one currency string of the compilation unit (§2023:15.68.3 AR3, AR4 a); not stated for a unit with several CURRENCY SIGN clauses | The currency string of the item's own PICTURE symbol (§2023:12.3.7.4 GR13). An item whose PICTURE has no currency symbol admits the unit's one currency string, and no currency string in a unit that has several. The rules of an argument-2 a program writes (AR2, AR3; COBOL1644) are not asked of the transfer. | The item accepts what it shows, and a program with two CURRENCY SIGN clauses is legal source whose screen items must be transferred. A currency string of the CURRENCY SIGN clause may hold what AR2 forbids in argument-2 (§2023:12.3.7.3 SR23 b). |

## 3. Binding and lowering

### 3.1 The principle: a screen item is a description, and its transfers are MOVEs the compiler already has

A screen record is not storage (section 2.1) and no screen item's content outlives a statement (section 2.11). So the typed model gains
**no record struct, no field and no byte image** for the SCREEN SECTION. What it gains is a description (layout, attributes, behavior) and,
per elementary item, two transfers the standard defines by existing statements:

- into the item: "the transfer of data in accordance with the MOVE statement rules" (§2023:14.9.11.4 GR13) and "as if a MOVE statement were
  executed with the screen item as the receiving field" (§2023:14.9.1.4 GR13);
- out of the item: `COMPUTE … = FUNCTION NUMVAL (screen-item)`, NUMVAL-C, or `MOVE screen-item TO receiving-field` (§2023:14.9.1.4 GR22),
  where the argument of NUMVAL and NUMVAL-C is the field's characters (section 2.8).

The binder therefore gives each elementary item a **conceptual item**: a compiler temporary of the item's own description (PICTURE, USAGE,
SIGN, JUSTIFIED, BLANK WHEN ZERO), and binds the two transfers through `MoveBinder.BindMoveOf` and the arithmetic binder exactly as the
temporal ACCEPT binds its conceptual integer (`BoundAccept.Conceptual`, `BoundAccept.Store`) and the report writer its SOURCE ("the sending
operand of an implicit MOVE statement", §2023:13.18.53.4 GR1). The conceptual item is where the MOVE into the screen item lands; it is
never NUMVAL's argument. A numeric item has a second temporary, its **device item**: a numeric-edited item the binder derives from the
PICTURE (`-9(i).9(d)`, the point written as the program's decimal separator, no sign position for an unsigned item, no point without
decimal places), and the device form of row I4 is the MOVE of the conceptual item to it. A numeric-edited item has a device item too,
used only for the field the operator did not change: the MOVE of the conceptual item to it de-edits the value and writes it in the same
numeric form. The store binds
`COMPUTE receiving-field = FUNCTION NUMVAL (text)` over an alphanumeric temporary that holds the field's characters, or NUMVAL-C, or the
MOVE. Editing, justification, the written point and sign, de-editing by NUMVAL, national conversion, the legality
table (`MoveTable16.Validity`, which is §2023:13.18.25.3 SR2 and §2023:13.18.56.3 SR1) and every edition difference of MOVE arrive with no
screen-specific copy. That is the one rule for all paths: a screen adds no conversion code to the compiler, the lowering or the runtime.

**A numeric screen item whose TO or USING operand COMPUTE does not take.** GR22 writes the transfer as a COMPUTE into the receiving field,
and the receiving field of a COMPUTE is numeric or numeric-edited (§2023:14.9.8.3 SR1), while the clause admits every operand the screen
item can be moved to (§2023:13.18.56.3 SR1: `PIC 9(3) TO` an alphanumeric item is legal). The two rules meet in this choice of ours: the
value NUMVAL or NUMVAL-C returns is stored in the screen item, and the screen item is moved to the operand, the MOVE the syntax rule
measures. For an operand COMPUTE takes, the store is the COMPUTE of GR22 itself.

**An item without FROM, USING and VALUE.** In an ACCEPT its initial value is that of §2023:14.9.1.4 GR13, "as if a MOVE statement were
executed with the screen item as the receiving field": the load is the MOVE of ZEROS for a boolean, numeric or numeric-edited item and of
SPACES for every other category. A DISPLAY does not show the item, which is no output item.

**Two binders.** `ScreenSectionBinder` runs with the data division: the entry tree, the clause hierarchy, the PICTURE and every rule that
reads the entry alone. `ScreenTransferBinder` runs when the procedure division's binders exist, because an identifier of LINE, COLUMN, a
color, FROM, TO or USING is a data reference like any other (subscripts, reference modification, qualification), and the transfers are
statements those binders make.

### 3.2 What is resolved at compile time

| Resolved by the binder | Left to run time |
|---|---|
| The screen-name table, qualification, GLOBAL scope (`DataNames`, which already declares screen-names) | |
| Every syntax rule of sections 2.2, 2.3, 2.6, 2.7, each with a diagnostic naming the edition's own rule | |
| The clause hierarchy: for each elementary item, the attribute set, the behavior flags, the color operands, input or output | Color identifiers' values; SET ATTRIBUTE settings |
| The field list: elementary items in declaration order, OCCURS expanded to a count per dimension | |
| The position recipe of each item (absolute, relative, defaulted; integer or identifier operand) | Identifier operands; the record's start; the terminal's size; hence validity, truncation, overlap |
| A constant layout, when every operand is an integer: positions relative to the record's start, and for a DISPLAY or ACCEPT the overlap warning of section 2.13 | |
| The conceptual item of each elementary item and its two bound transfers | The transfers' execution |
| For each screen-name a statement may reference: the range of field ordinals it covers | |
| Whether a screen-name is legal for ACCEPT (§2023:14.9.1.3 SR4) | Whether any input field participates (CRT status 8000) |

### 3.3 The model

`ScreenModel` (new, `Binding/ScreenSection/`, beside `ReportModel`) is the binder's result for one screen record:

- `ScreenItemModel`: the entry's tree. A group holds its children; an elementary item holds its `Fact`s after the hierarchy is resolved:
  position recipe, attribute set, behavior flags (AUTO, FULL, REQUIRED, SECURE), color operands, OCCURS chain (at most two counts),
  category and size, the conceptual item, the device item of a numeric item, the bound load (`BoundMove`s or a literal recipe) and the
  bound store (`BoundMove`, or `BoundCompute` over the field's characters, and for the COMPUTE its form under EC-SIZE-TRUNCATION checking,
  `ScreenStore.Checked`, row U13).
- A statement on a screen-name acts on that entry and every entry subordinate to it: `ScreenItems.Covered(item)` reads them from the
  record's entries in declaration order, so no range is stored.
- An OCCURS item's transfers are bound once, against two occurrence-number temporaries that subscript the FROM, TO or USING operand
  (the shape `ValidateLoop` and `InitializeLoop` use), never once per occurrence.

Bound statements (`Binding/Bound/BoundScreen.cs`), each one node with operands as ordinary `BoundOperand`s:

- `BoundAcceptScreen(ScreenModel Record, ScreenItemModel Item, BoundOperand? Line, BoundOperand? Column, OnException, NotOnException)`
- `BoundDisplayScreen(…same…)`
- `BoundSetScreenAttribute(ScreenModel Record, ScreenItemModel Item, ScreenAttributeChange[] Changes)`, one change per attribute in the
  order written, each with its ON or OFF setting.

The exception phrases, the EC-SCREEN raise sites and the CRT status and cursor stores are not fields of these nodes' own invention: the
phrases are the statement's `conditionalPhrases` bound by the mechanism CALL's ON EXCEPTION uses, the raise sites are `EcRaiseSite`s, and the
SPECIAL-NAMES items are `Place`s held once in the unit's configuration slice (`ConfigurationSlice.Screen`), which each
`BoundAcceptScreen.SpecialNames` references. `ScreenSpecialNameClauses` keeps the two clauses when the SPECIAL-NAMES paragraph is walked and
the pass `ResolveScreenSpecialNames` names their data items once the unit's data division is bound; a contained program shares its
container's instance, and the outer level of a class keeps none (§2023:12.3.7.3 SR1). A statement holds its record by reference, so the
generated walks of the bound tree do not enter it: `UsageCollectionPass` reads each declared record's operands and transfers once, and
`BoundStores` answers for a statement from the transfers of the entries it covers.

`AcceptDisplayBinder.ScreenFormatOf` already tells the screen format from the device format (the operand is a screen-name, or the
positioning phrase proves it). It stops reporting and starts returning the bound node. `SetBinder` does the same for format 6.

**Rejected: a record struct per screen record**, with a string field per item. It would give SET ATTRIBUTE and the engine somewhere to keep
state, but it invents storage the standard denies (section 2.1), makes a screen item addressable by code paths that must then be closed one
by one (MOVE, INITIALIZE, CALL arguments), and the content would be dead between statements.

**Rejected: expanding each statement at bind time into a series of MOVE, device DISPLAY and device ACCEPT statements** (the shape of
INITIALIZE and VALIDATE). DISPLAY screen alone could be written that way; ACCEPT cannot, because the operator moves between fields in an
order no bind-time series knows, and two statements would then own two models of one screen.

### 3.4 Lowering: one engine per screen record, shared by the three back ends

The report writer is the precedent, and its emit family `EmitFamily.ReportScreenCommunicationSections` already names this section.
`ReportSectionEmitter` gives each report an engine field (`__RPT_n`, a `CobolReport`) built in `__Activate`, with compose methods the engine
calls back. The screen lowering has the same shape, in `Lowering/Verbs/ScreenSectionEmitter.cs` and `ScreenStatementEmitter.cs`:

- per screen record an engine field `__SCR_n` of the runtime type `CobolScreen`, constructed once for an instance of the class: in
  `__Activate` under the instance's guard `__screensConstructed`, or in an OO half's constructor. An engine belongs to an instance
  because its callbacks read that instance's data. Its layout table is one
  `ScreenFieldSpec` per entry of the record, groups included (parent, size, category, attribute flags, behavior flags, the LINE, COLUMN
  and color operands, the OCCURS integer, and for a number `FullDigits`: how many digit characters its PICTURE shows when
  no zero is suppressed, which the FULL clause is tested with, section 4.4);
- per screen record its attribute settings, a `ScreenAttributeSettings` the engine is constructed over (section 2.11). Where the
  instance holds the unit's static data, the construction passes a new one, and a new instance is the initial state. In a unit whose
  static data are in a static storage object (`DataBindResult.UnitStaticWs`: a function, a recursive program) the settings are its field
  `__SCR_n_Attributes`, the engine of each activation reads it, and the object's `__Reset` assigns it a new one beside the unit's other
  static data (`ScreenSectionEmitter.AttributeResets`, called by `RecordStructEmitter`; a unit that has such a field has
  the object, `DataBindResult.HasStaticStorage`);
- per screen record five generated methods, which the engine receives as delegates. Two of them are the only screen code that touches
  the program's data:
  `string __SCR_n_Load(int item, int occurrence1, int occurrence2)` stores the occurrence numbers in the item's occurrence temporaries,
  runs the item's bound load and returns the characters of the item's device form (row I4) whole, before the engine fits them to the
  field; `ScreenConditions __SCR_n_Store(int item, int occurrence1, int occurrence2, string text)` puts the field's characters in the
  store's temporary and runs the bound store. It answers the one condition that kept the field from being transferred, or none:
  EC-DATA-INCOMPATIBLE when the argument rule of NUMVAL or NUMVAL-C refuses the characters, and EC-SIZE-TRUNCATION when the COMPUTE
  has a size error where the executing ACCEPT checks that condition. One method serves every ACCEPT of the record, so the method asks
  at run time: the statement that enables EC-SIZE-TRUNCATION makes its engine call inside the checking scope every statement guard
  opens (`CheckingScopeEmitter.SizeCheckingScope`, which GENERATE and TERMINATE use for the implicit arithmetic of a report), and the arm of a
  COMPUTE reads `ExceptionEngine.IsChecked(CheckedCondition.SizeTruncation)` and runs either the store's size-checked steps (`ScreenStore.Checked`, a
  COMPUTE with ON SIZE ERROR that sets a latch, so the receiving item is unchanged by the arithmetic emitter's own rule) or the plain
  ones. A compilation group that checks no exception condition has the plain steps alone. Each of the two methods is a `Switch` over
  the item number whose arms are the MOVE emitter's and the arithmetic emitter's own nodes;
- the third, `string __SCR_n_Unchanged(int item)`, which the engine asks right after `Load` of an input field: the characters
  `Store` receives when the operator does not change the field. They are the item's whole device form, which for a numeric-edited item
  is the numeric form of its value (`ScreenLoad.NumericForm`, row I4), so an unchanged `**9.99` field returns the value it shows;
- the fourth, `bool __SCR_n_Consistent(int item, string text)`, the consistency rule of §2023:14.9.1.4 GR20 for the editor. It
  holds no rule: the lowering takes the NUMVAL or NUMVAL-C reference of the item's own store and renders the TEST-NUMVAL or
  TEST-NUMVAL-C function over it (`ScaledFunctionRenderer.ArgumentTestOf`), so the editor, the store and the function a program writes ask
  one runtime rule with one set of arguments (edition, arithmetic, decimal point, currency string). `Store` asks the same test before it
  transfers;
- the fifth, `long __SCR_n_Operand(int index)`, for the identifier operands of LINE, COLUMN and the color clauses, read
  when the engine asks;
- per statement: evaluate the AT operands; `__SCR_n.Display(item, line, column)` or `.Accept(item, line, column, cursor)`, where `item` is the entry the statement names;
  store the CRT status and, when the outcome has a cursor position, the cursor locator through `PlaceTree`; then raise the one
  condition of the returned `ScreenOutcome` that row U7 names among those checking enables (`ConditionRaiseEmitter`: the condition is only set
  when the statement's ON EXCEPTION phrase takes it, and otherwise it selects a WHEN phrase or a declarative, or ends the run unit
  when it is fatal, `EcInfo.IsFatal`), and select the phrase with the code every conditional statement uses: the exception phrase
  when the CRT status is not 0000 or an enabled EC-SCREEN condition or EC-DATA-INCOMPATIBLE happened (§2023:14.9.1.4 GR24, GR25;
  §2023:14.9.11.4 GR17 to GR19). EC-SIZE-TRUNCATION is raised whether or not the phrase is written, and after it no phrase is
  selected. The statement's questions of an outcome are the members of the runtime's `ScreenStatement`. `SET … ATTRIBUTE` is one call for each written ON or OFF list, `__SCR_n.SetAttribute(item, attributes, on)`.

Everything above is emit-tree nodes over `RuntimeRefs` members marked `[GeneratedCodeCallable]`, so the C# printer, the Cecil writer and
the SRM writer receive it with no back-end code at all (DESIGN-emit-tree.md). The engine's callbacks are delegates over the five
methods, as the report engine's `Func<string>` compose callbacks are. `ScreenProgramTests` runs compiled programs on the three back ends.

A GLOBAL screen record referenced from a contained program is reached as a GLOBAL report is: through the declaring program's instance.

**Rejected: a delegate per field** (the report writer's per-line shape). A 20 by 50 table would need a thousand closures; methods with
the occurrence numbers as arguments cost the same code for one occurrence or a thousand.

**Rejected: emitting terminal calls from the lowering** (cursor moves and attribute writes as emit-tree nodes). It would put the device in
generated code, freeze today's device protocol into every compiled program, and make the field editor impossible to replace without
recompiling the user's programs. The generated code knows fields and values; the runtime knows terminals.

## 4. The runtime model

Four layers, each usable and testable without the one below it. All live in `src/WiseOwl.Cobol.Runtime/Screens/`.

```
generated code ──▶ CobolScreen (engine: placement, statement steps, attribute settings)
                      │  uses
                      ▼
                   FieldEditor (ACCEPT: keys in, field contents and cursor out; no I/O)
                      │  draws on
                      ▼
                   VirtualScreen (cells, attributes, cursor, default colors; no I/O)
                      │  presented by
                      ▼
                   ITerminal (the device: size, present, read a key, bell)
```

### 4.1 `VirtualScreen`: the screen the program has, separate from the device

A grid of cells (`char`, `ScreenAttributes`, foreground and background color number or default) of the terminal's size, a cursor (line,
column, visible), and the screen's default colors (§2023:13.18.7.3 GR3). Operations: put a run of characters with attributes, clear to end
of line, clear to end of screen, clear all, BLANK SCREEN (set the default colors a color clause gives, then clear all), scroll one line,
resize, and the screen as text (`ToText`: the lines without trailing spaces, for the dump setting and the tests). A color of -1 in a put
is the screen's default color (row I5). Every operation keeps to the grid, so a placement made for a larger terminal is clipped (row
U10). It records what happened since it was last presented: the lines it scrolled, and one range of changed columns for each line,
counted from the scrolled lines. A device DISPLAY at the last line (row I13) therefore costs the device one line feed and one line,
not a redraw. A new screen and a resized one are changed in every cell. It also records where a run begins (`BeginsRun`): what one put
or one clearing wrote is a run, the unit a device lays out when a character is wider or narrower than a cell (section 5.6). The runs
move with their cells and are no part of the record of changes.

It exists for four reasons: rules are applied to it with no device present (a service, a test); the device layer writes only differences;
a resize or a return from another program's output is repaired by presenting it again; and a test reads it directly. One `VirtualScreen`
belongs to a terminal, not to a screen record and not to a run unit (section 4.2): all screen records and device DISPLAYs of every run
unit that has the terminal draw on the one screen.

### 4.2 `ITerminal`: the device abstraction

```csharp
public interface ITerminal
{
    TerminalSize Size { get; }                 // lines and columns available now
    bool HasKeyboard { get; }                  // false: ACCEPT screen completes with CRT status 9001
    void EnterScreenMode(VirtualScreen screen);// first screen statement on the terminal; once for a session
    void Present(VirtualScreen screen);        // make the device show the screen (differences only)
    TerminalKey? ReadKey();                    // blocks; null when the input has ended
    void Bell();
    void LeaveScreenMode();                    // end of the last run unit that uses the screen; idempotent
}
```

`RunUnit.Terminal` holds it, beside `RunUnit.Clock` and for the same reason: a device is given to a run unit, not taken from the process, and a test or
a host supplies another one. Implementations are section 5's. `TerminalKey` is a closed value: a character (one UTF-16 code unit, or a
surrogate pair delivered as two), or one of the named keys of section 4.4.

**Who owns the device: the terminal owns its screen and its screen mode, and run units use them.** The runtime keeps one session for
each terminal object (`TerminalSession`, found by the object's identity): the terminal's `VirtualScreen` and the number of run units that
use it. A run unit joins the session of its terminal at its first screen statement and leaves it when it ends. The first run unit to join
begins with a new, cleared screen, and `EnterScreenMode(screen)` is called; when the last one leaves, `LeaveScreenMode()` is called and
the screen ends. So a terminal sees one `EnterScreenMode` and one `LeaveScreenMode` for a session and the same screen in every `Present`
between them, whichever run unit draws.

The case that decides it is a run unit started by another one: a program in screen mode calls .NET code that runs `RunUnit.Run`, or a
host gives one terminal to several run units. The new run unit inherits the terminal with the rest of the host configuration, as it
inherits the clock. It draws on the screen the operator is looking at, because that is the screen of the device, and its end takes
nothing from the run unit that started it: the terminal stays in screen mode and the outer run unit's next statement finds the virtual
screen equal to what the device shows. A screen for each run unit on one device would make each of them wrong about the device after
the other drew. A run unit that is to have no part in the screen is given another terminal by its host (`new NoTerminal()`), which has a
session of its own; a run unit that was given no terminal at all has a `NoTerminal` object of its own for the same reason. A run unit
whose host assigns another terminal between two statements leaves the one session and joins the other, and draws on that terminal's screen.

Run units that share a terminal take turns at it, as a nested one does while the outer one waits: the session guards its count, not the
screen. The report of an abnormal termination (§2023:14.6.12) is written after the run unit left its session, so it appears on the
terminal as the run unit found it; when an outer run unit still uses the screen, the device stays in screen mode and the report is text
on standard error like any other (section 5.4).

### 4.3 `CobolScreen`: the engine

State: the layout (immutable), the five callbacks (load, store, consistent, operand, unchanged), and a reference to the record's
`ScreenAttributeSettings`: what SET ATTRIBUTE changed, one setting for each entry, none until the first SET. The settings are an object
apart from the engine because "screen item attributes in a source element that is not an initial program are treated as static items"
(§2023:8.6.4), one copy in the run unit, while an engine and its callbacks belong to one activation of a function or of a recursive
program. The generated code keeps the settings where the source element's static items are and builds every engine of the record over
them. `item` is the index in the layout of the entry the statement names; its fields are those
of the entry and of its subordinates.

Every statement begins alike. The engine asks the current run unit for its terminal's screen (`RunUnit.Screen`, a `RunUnitScreen`): the
run unit's first screen statement joins the session of its terminal (section 4.2), which creates the terminal's `VirtualScreen` and calls
`terminal.EnterScreenMode(screen)` when no other run unit uses it; every statement gives the screen the terminal's size now (rows I12 and
U10); and `RunUnit.Terminate` leaves the session before it closes the files, after a normal or an abnormal ending. An `IOException` from
`EnterScreenMode` is row I7's 9002: the statement draws on the screen and presents nothing, EC-SCREEN-IMP is among its conditions, and the
next statement asks the terminal again. An `IOException` from `Present` or `Bell` is the device failing during the statement: the same
row, and the terminal is taken out of screen mode until the next statement asks it to enter. A terminal that enters screen mode shows
nothing of the screen yet, so the session marks every cell of the screen changed before each `EnterScreenMode`: after a failure the
screen is the one the session has, and the whole of it is shown again. Each identifier operand is read at most
once in a statement.

`Display(item, line, column)`:
1. `ScreenPlacement.Place(layout, item, line, column, operand, terminalSize)`: a pure function that walks the record by section 2.4 and
   returns, for every field of `item`, its line, column, visible length, participation, and the conditions of its placement. The engine
   records those of the fields the statement references.
2. Bell once if a participating field of the statement has BELL.
3. For each participating field of the statement in order: BLANK, ERASE, then for an output field `Load`, fit the device form to the
   field's positions (row I4: drop leading integer zeros, else asterisks) and put the characters on the virtual screen with the field's
   attributes and colors. BLANK and ERASE are those of the entries the statement references: the named entry and its subordinates.
   A group writes BLANK SCREEN only, and the clause of a group from the named entry down acts once, before the first participating
   field of the group; a group above the named entry does nothing, so `DISPLAY` of one item refreshes that item and leaves the rest
   of the screen. The cursor is left after the last character drawn (row U4).
4. Overlap test over the participating output fields of the statement.
5. `terminal.Present`, then the dump of section 5.2. Return the `ScreenOutcome`: CRT status `0000`, the conditions, the first of them.

`Accept(item, line, column, cursorLocator)`:
1. Placement as above. The terminal is not in screen mode: return 9002; the same when the device fails later in the statement, before
   anything is transferred. No participating input field in the statement: return CRT status 8000, with the placement conditions.
2. For each participating field of the statement that has character positions: `Load`, which for a field with no source answers the
   category's fill (§2023:14.9.1.4 GR13); fit the device form to the field's positions and draw it, except that a SECURE input field
   draws nothing. DISPLAY fits and draws the same way. For an input field ask `Unchanged(item)` right after its `Load` and keep the
   answer: what the field transfers when the operator does not change it, which is the whole device form, and for a numeric-edited
   item the numeric form of its de-edited value (row I4), because edited characters such as `**12.50` are no argument of NUMVAL-C.
3. Overlap test over the participating input fields.
4. No keyboard: present and return 9001; nothing is transferred. Otherwise run the `FieldEditor` loop: place the cursor, present,
   `key = terminal.ReadKey()`, apply, sound the bell for a refused key, draw the input fields again in order (the later over the earlier,
   row I1); until the editor answers with a termination. A null key is the end of the input: section 2.14 rows I3 and I7.
5. For each participating input field in order, `Store(text)`: the field's characters when the operator changed the field (with the
   positions beyond the end of the line as they were, row U8), else the answer of `Unchanged` kept in step 2, so an untouched field
   returns its value even when the field showed asterisks. `Store` answers a condition, which the statement has among its own: none
   when the field is transferred; EC-DATA-INCOMPATIBLE when the argument rule refuses the characters, which makes the status 8001
   (possible only when the input ended, row I3); EC-SIZE-TRUNCATION when the COMPUTE of §2023:14.9.1.4 GR22 a or b has a size error
   where checking for it is on (§2023:14.7.5), which leaves the status and the cursor locator what the key made them. In both the
   receiving item is unchanged and every other field is transferred. The fields are transferred after every termination of the
   editor, the end of the input included.
6. Present, then the dump. Return `ScreenOutcome(crtStatus, conditions, first, cursorLine, cursorColumn)`; the cursor numbers are 0 when
   the cursor locator is not to be stored (rows U5 and U6).

`ScreenOutcome.Conditions` is the set of the five EC-SCREEN conditions and EC-DATA-INCOMPATIBLE that the events of the statement would
raise; the generated code raises those checking enables (section 2.10). The engine never asks whether checking is on.

### 4.4 `FieldEditor`: the ACCEPT state machine

A pure class: constructed over the participating input fields (position, visible length, category, PICTURE facts, flags, initial content),
it takes one `TerminalKey` at a time and answers `Applied` (it changed field contents or the cursor), `Refused` (the bell) or
`Terminated` (its `CrtStatus` holds the status).
It performs no I/O, so every rule below has a unit test that is a list of keys and an expected state.

State: the current field and offset; per field its content, whether the cursor has entered it (for FULL and REQUIRED), and whether it was
changed. Insert or overtype mode, initially overtype.

| Key | Action (row I8, I9 of section 2.14) |
|---|---|
| A graphic character | A character outside the basic plane arrives as the two halves of its surrogate pair and is entered when the second arrives, as one character of two positions: it needs both, so it is refused at the last position of a field; half a pair is never entered. Checked against the field's category first: a numeric item takes the characters NUMVAL admits, a numeric-edited one those NUMVAL-C admits with the program's currency sign and decimal point, alphabetic takes letters and space, boolean `0` and `1`; anything else is refused. Stored at the cursor (overtype) or inserted (the last position falls off). The cursor moves right; at the last position it stays (row U9) unless AUTO, which moves to the next input field or, with none, terminates with 0000 (§2023:13.18.3.3 GR4, GR5); when the tests of leaving the field or of the terminator fail, the character stays, the cursor stays and the answer is `Refused`. SECURE: stored, not drawn, the cursor moves (row I10). |
| Left, Right | One character within the field (both positions of a surrogate pair: the cursor never stands on the second half, wherever it comes from); at the field's edge, the previous or next input field's last or first position. Refused at the first position of the first field and the last position of the last. |
| Home, End | First position of the field; after its last non-space character. |
| Tab, Down | First position of the next input field in declaration order, wrapping to the first. With one input field the cursor goes to its first position and no test is made, because the cursor moves to no other item. |
| Shift+Tab, Up | The previous input field, wrapping. |
| Backspace, Delete | Remove the character before or at the cursor, both positions of a surrogate pair; the rest of the field shifts left and a space enters at the right for each position removed, in a boolean field a `0`. A numeric field takes the space too: its characters are an argument of NUMVAL, which admits spaces after the number, and a zero there would multiply the value by ten. Backspace at the first position is refused. |
| Insert | Toggle insert and overtype. |
| Enter | The terminator. Refused unless every entered FULL field and every entered REQUIRED field is satisfied (§2023:13.18.26.3 GR3, §2023:13.18.47.3 GR3) and every changed field is consistent (row I2). Then `Terminated(0000)`. |
| F1 to F24 | `Terminated(1001 … 1024)`; FULL and REQUIRED are not tested (GR5 of each). The consistency of every changed field is tested (row I2). |
| Page Up, Page Down, Escape | `Terminated(2001)`, `(2002)`, `(2005)`; as a function key. |
| Any other key | Refused. |

Leaving a field by any cursor-moving key first tests REQUIRED for that field (§2023:13.18.47.3 GR3) and its consistency (row I2); a failed
test refuses the key. Consistency is the edition's own NUMVAL or NUMVAL-C argument rule, asked of the runtime function the transfer will
call, so the editor and the transfer cannot disagree.

The editor works on characters alone; of the PICTURE it knows one number, `FullDigits` (below). A numeric field arrives as its device form (row I4), with a written separator
and sign, and the operator edits it as text: over `  12.50` the operator may key `7`, `-3` or `123.45` as far as the positions allow, and
what stands in the field at the terminator is NUMVAL's argument. A field showing asterisks is consistent while unchanged and must be keyed
to a NUMVAL argument once changed. A numeric-edited field shows the edited characters the MOVE produced and NUMVAL-C de-edits what the
operator leaves. The editor never re-edits what the operator typed; the next DISPLAY or ACCEPT of the item does, through the MOVE.

The changed flag is what "entered" means in rule GR20: consistency is asked of changed fields only, and an unchanged field is transferred
from its whole device form (section 2.8).

A surrogate pair stays whole under every key. In overtype a character keyed over one half of a pair replaces the pair, the other position
taking a space; in insert mode a pair whose second half would fall off the field goes whole. A pair that the end of the line cuts (row U8)
is beyond the operator's reach with both halves. So a field never transfers half a character, which no MOVE could encode.

REQUIRED asks whether a number is zero, and asks it of what the field transfers (row I4): the whole device form of an unchanged field, so
a value the positions cannot show (asterisks) is not taken for zero. An alphabetic field is tested as an alphanumeric one.

FULL for a number (§2023:13.18.26.3 GR3 c): "either the value shall be zero, or there shall be no digit position in which zero suppression has taken effect".
A digit position in which it has taken effect shows no digit, so the test is a count: the field is full when it shows at least as many
digit characters as its PICTURE has places for them. That number is the layout's `FullDigits`, which the compiler takes from the PICTURE:
every digit position (`9`, `Z`, `*`, and all but the first symbol of a floating insertion string) on both sides of the decimal point,
and every `0` insertion position. `-9(3)` has 3, `99B99` 4, `ZZ9.99` and `$$$9.99` 5, `ZZ00` 4. So a space in a sign position, or of a `B`
or a `CR`, does not keep a field from being full, and a space, an asterisk or the floating currency sign in a digit position does. A count
and not a mask of positions, because the operator keys free text (the transfer is NUMVAL-C over it): `123` keyed at the left of `-ZZ9`
fills the item wherever its digits stand. A numeric field's free text (row I4) has the decimal separator and the minus sign in positions
its PICTURE does not have, so it is full as well when no position is blank: it has no place for another digit.

When the input ends before a terminator the editor answers 8001 if a changed field is inconsistent, else 9001 (rows I3 and I7).

JUSTIFIED shapes the MOVE into the item and nothing in the editor.

**Rejected: a picture-driven editor** that keeps the insertion characters fixed and lets the operator type digits only (Micro Focus's
style). It is friendlier, but it is a second implementation of numeric editing beside the MOVE, it has to decide what every PICTURE symbol
means under the cursor, and the standard's transfer is NUMVAL-C over free text. It can be added later inside `FieldEditor` without touching
any other layer.

## 5. The terminal layer

### 5.1 Decision: ECMA-48 control sequences written by our own code, keys read through `System.Console`, no library

| Alternative | Finding | Verdict |
|---|---|---|
| `System.Console` alone (`SetCursorPosition`, `ForegroundColor`, `ReadKey`) | It has no bold, faint, blink, underline or reverse attribute, so the attribute clauses need control sequences anyway. Its cursor queries on Unix send a cursor-position request to the terminal (measured, M4): a caller must never ask. On a redirected Windows handle every positioning member throws (M1). | Rejected for output. Used for input and size. |
| Control sequences for output and our own raw-mode input (`termios`, `ReadConsoleInput`) | Output is a few hundred lines and identical on the three systems. Raw input needs `tcsetattr` with a structure that differs between Linux and macOS, and signal handling, which `System.Console` already does. | Output: chosen. Raw input: rejected. |
| `Console.ReadKey(intercept: true)` for input | Decoded a letter, F1, Up, Tab, a CJK character and Enter identically under a Windows pseudoconsole and a Linux pty, and `Console.WindowWidth` followed a resize on both (M2, M3). | Chosen. |
| A terminal UI library (Terminal.Gui, Spectre.Console) | Permissive licences as published (not re-read for this design). Each is a toolkit with its own layout, loop or rendering model; none supplies COBOL's field rules; each would become a dependency of every compiled COBOL program, and `WiseOwl.Cobol.Runtime` has none today. | Rejected. |
| curses (ncurses, PDCurses) through P/Invoke | A native library per platform beside every program, no Windows build of ncurses in the box, and terminfo lookups for terminals that all speak the same sequences today. | Rejected. |

The cost of the choice is that the layer is ours to maintain: about one file for the writer, one for the key decoder, one for each
terminal. The benefit is a runtime with no third-party dependency, no licence in the user's deployment, and nothing a trimmer cannot see.

### 5.2 The implementations of `ITerminal`

| Type | Chosen when | Screen | Keyboard |
|---|---|---|---|
| `ConsoleTerminal` | standard output is a terminal | control sequences through `Console.Out` | `Console.ReadKey` when standard input is a terminal, else the key stream of standard input |
| `StreamTerminal` | standard output is redirected | none: the virtual screen is kept and nothing is written (or, under `WISEOWL_COBOL_TERMINAL=vt`, control sequences through `Console.Out`) | the key stream of standard input |
| `NoTerminal` | a run unit a host embeds, unless the host assigns one; an object of each such run unit, so that two of them share no screen (section 4.2) | none | none: ACCEPT screen gives 9001 |

Only a process entry installs a console terminal, by the rule `StandardStreams` states for the console's encoding: "A host's process console
belongs to the host". `ProgramTable.RunModule` is that entry (the CLI's `--run` starts the compiled program as a process of its own, whose
entry it is): `ProcessTerminal.Install` gives the run unit a terminal that chooses and constructs its device at the first call of a member,
so a program with no screen statement constructs none and reads no setting. A host that embeds a run unit gets `NoTerminal` and may assign
`StreamTerminal` over its own reader and writer, or its own `ITerminal` (a GUI window, a web socket); a terminal a host assigned is kept.

Environment (the `WISEOWL_COBOL_*` convention, read through `EnvironmentSetting`):

- `WISEOWL_COBOL_TERMINAL` = `auto` (the table above), `vt` (write control sequences to standard output whatever it is: for `tee`,
  `script`, a remote shell without a pty), `none` (no screen and no keyboard).
- `WISEOWL_COBOL_TERMINAL_SIZE` = `<lines>x<columns>`: the size when no device reports one. Default 24x80.
- `WISEOWL_COBOL_SCREEN_DUMP` = a file: after every screen statement the virtual screen is appended to it as text (section 6.2): a heading
  line `=== screen N: L lines, C columns, cursor LINE,COLUMN shown|hidden ===`, the L lines with trailing spaces removed, then a line
  `LINE,FIRST-LAST: HIGHLIGHT ... foreground N background N` for each run of cells that has an attribute or a color (`ScreenDump`). Before
  its closing ` ===` the heading says `, bell N` when the process's terminal was asked for N audio tones since the dump before, and
  `, default foreground N background N` with the default colors the screen has, each only when set.

A value of a setting that the runtime cannot read stops the run, as for every other setting.

### 5.3 Output: the writer

`VtWriter` turns the changed cells of a `VirtualScreen` into ECMA-48 sequences: cursor position (CUP), erase in line and display (EL, ED),
select graphic rendition (SGR 0, 1 HIGHLIGHT, 2 LOWLIGHT, 4 UNDERLINE, 5 BLINK, 7 REVERSE-VIDEO, 30 to 37 and 40 to 47 for the colors, 39
and 49 for the defaults), cursor visibility (DECTCEM: the cursor is hidden while anything is drawn and shows again in its own place, row
U4), and BEL. COBOL's color numbers are not ECMA-48's: 1 blue, 3 cyan, 4 red and 6 brown/yellow map to 34, 36, 31 and 33.

- Every stretch it draws is positioned absolutely first. Nothing depends on where the device left its cursor, and the layer never asks
  the device for the cursor position.
- It keeps a copy of what the device shows and writes the cells that differ, on the lines the virtual screen records as changed. It erases
  the display when it begins (after a line feed for every line, so that what the device showed moves into the scrollback), when the size
  changes, and when every line is changed (`VirtualScreen.Invalidate`). Up to five positions the device already shows, between two that
  differ, are written again when they have the selected rendition: that is shorter than a cursor position over them.
- A screen that scrolled (`VirtualScreen.ScrolledLines`: a device DISPLAY in the last line, row I13) is scrolled on the device. The writer
  selects the plain rendition, puts the cursor in the last line and writes one line feed for each line, so the lines that come in are
  empty in the device's own colors and the lines that leave go into its scrollback; it moves its copy of what the device shows the same
  way and then writes the changed columns, which the screen counts from the scrolled lines. A line of a log therefore costs its own
  characters, one line feed and three cursor positions (34 characters for a line of nine in the last line of 24), and nothing is
  erased. When the screen scrolled by all its lines nothing the device shows is left, and it is drawn whole.
- A control character of the data is drawn as a space: a data item never sends the device a control function.
- The main screen buffer is used, never the alternate one: a program's device DISPLAYs before, between and after its screens stay in the
  scrollback, and a program that ends leaves its last screen visible.
- On Windows the console terminal enables virtual terminal processing on the output handle (`GetStdHandle`, `GetConsoleMode`,
  `SetConsoleMode`, three source-generated P/Invokes in `Interop/Kernel32.cs`) and restores the mode on leaving. Under the Windows 11 pseudoconsole of the probe the sequences were interpreted without the
  call (M2); a classic console host needs it (not measured). The characters go through `Console.Out`, which on a Windows console is the
  wide-character interface `StandardStreams` installed, so no code page is touched.
- `LeaveScreenMode` resets the rendition, shows the cursor, puts it below the lowest line drawn and restores the console mode. It runs at
  the run unit's end, from `AppDomain.ProcessExit`, and, where standard output is the device, at the ends that unwind nothing
  (`UnwoundlessEnds`: SIGINT, SIGTERM, SIGHUP, SIGQUIT and an exception no one handles). The process then ends by the signal, and .NET gives
  a Unix terminal its echo and line editing back, which it does for a registered signal only (M11). A terminal that takes no output is
  waited for two seconds, not for ever.

### 5.4 The same device for device ACCEPT and DISPLAY

Before the first screen statement of a run unit nothing changes: `DISPLAY` is `Console.Write`, `ACCEPT` reads a line of `Console.In`. A
program with no screen never constructs a terminal.

**One rule for device DISPLAY.** The writer of a terminal that has one belongs to a `ScreenDevice`, for the console and the stream terminal
alike. While the terminal is in screen mode, a standard stream that writes to the terminal's device draws on the virtual screen: when the
terminal's writer is `Console.Out` (a console, or any standard output under `WISEOWL_COBOL_TERMINAL=vt`), `Console.Out` is a writer that puts
its text on the virtual screen at the cursor (`DeviceText`: a line feed moves to column 1 of the next line; at the last line the screen
scrolls) and presents it. So:

- the lowering of device DISPLAY does not change, and a module compiled before screens existed behaves correctly when a program it calls
  has put the terminal in screen mode;
- the virtual screen always equals what the device shows, which is what makes the differential writer, a BLANK SCREEN after a device
  DISPLAY and repainting after a resize correct;
- `Console.Error` is replaced by the same writer when it writes to the same device: it is the writer of standard output, or both standard
  streams are the console. A `DISPLAY … UPON SYSERR` and a report of the runtime are then text at the cursor like any device DISPLAY. A
  standard error that goes elsewhere keeps its writer; the user documentation says so;
- a terminal whose writer is not `Console.Out` is a device of its own: a stream terminal with no writer (standard output redirected, the
  default: a test's result lines are exactly its `.out` lines), or one that a host made over its own writer. Device DISPLAY writes its line to
  standard output, which is no part of that device, so nothing of the screen is disturbed;
- standard output that a terminal took is given back when the terminal leaves screen mode, at the process's exit and at a signal that ends the process too.

**One rule for device ACCEPT.** Standard input has one position. When a terminal's keys are the key stream of `Console.In`, the terminal
makes its reader of line ends `Console.In` (`LineEndReader.Of`), and every terminal that reads standard input has that same reader, whichever run
unit it serves: device ACCEPT and screen ACCEPT read the one stream, in order. When the keys are the console's keyboard, `EnterScreenMode`
replaces `Console.In` with a reader whose `ReadLine` runs the field editor over one unnamed alphanumeric field from the cursor to the end of
the line.

**The console's keyboard.** When standard input is the terminal, the keys are those of `Console.ReadKey`. A Unix terminal shows what is
typed at its cursor and holds it until a line is complete for as long as the process has not asked `System.Console` for a key (M10), so
`EnterScreenMode` asks once whether a key is available. From then on what the operator types while the program computes is not shown
over the screen, and it is the keys of the next ACCEPT. What was typed before the first screen statement stands above the screen, which
begins on an empty display, and the terminal has made a line feed of its Enter; the console terminal reads a line feed from the
keyboard as Enter, as the key stream does, so those keys too are the keys of the first ACCEPT. Control with J, which sends a line feed,
is therefore Enter as well.

**The key stream.** When standard input is not a terminal, `KeyStreamDecoder` reads characters from `Console.In`: a line feed, a carriage
return, and a carriage return with its line feed are each one Enter, a horizontal tab is Tab, backspace and U+007F are Backspace, the xterm
and VT220 sequences are the named keys (`ESC O P` or `ESC [ 1 1 ~` is F1, `ESC [ A` is Up, `ESC [ Z` is Shift+Tab, `ESC [ 5 ~` is Page Up;
Shift with F1 to F12, a second parameter of 2, is F13 to F24), an escape followed by anything else is Escape and what follows stays in the
stream, any other control character and any other sequence is a key the editor refuses, any other character is itself, and the end of the
stream is the end of the input. A carriage return is Enter when it arrives, with no look for its line feed, so an operator's Enter through a
pipe ends the ACCEPT at once. The line ends are read through `LineEndReader`, which gives each as one line feed and drops the line feed after
a carriage return at the next read. A character the decoder read to decide a sequence and does not use (after an escape, or in a sequence that is
cut off) goes back to that reader, not into the decoder. So the reader stands after the characters of the last key, and a device ACCEPT after a
screen ACCEPT reads everything that follows them. `printf 'ABCDE\n' | prog` therefore types ABCDE and presses
Enter, which is also what GnuCOBOL does with that input (conformance-suite/gnucobol PB9084).

### 5.5 Size, resize, no terminal

- Size is `Console.WindowHeight` by `Console.WindowWidth` on a console (M2, M3). With output redirected those members throw on Windows and
  answer 24 by 80 on Linux (M1), so `StreamTerminal` never calls them and uses the configured size.
- The size is read at the start of each screen statement and fixes that statement's placement (row U10). Between keys of an ACCEPT the
  terminal compares the size; on a change it resizes the virtual screen and presents all of it. No signal handler is installed for the size.
- A service, a CI job or a pipe has no screen. DISPLAY screen then does everything but draw; ACCEPT screen reads the key stream; with no
  input at all it completes at once with CRT status 9001 and runs ON EXCEPTION. No screen statement blocks or fails for want of a device.

### 5.6 Characters wider than a column

The screen model counts character positions (row I11). .NET has no East Asian width property (`CharUnicodeInfo` has no such member, M5),
so the runtime carries a generated range table from the Unicode Character Database's `EastAsianWidth.txt` and the zero-width categories:
`ScreenCellWidth`, generated by `scripts/unicode/generate-screen-width-table.py` from the pinned files of `data/unicode/`. Two cells:
East_Asian_Width W or F. No cell: General_Category Mn, Me or Cf, except U+00AD SOFT HYPHEN, and the conjoining Hangul medial vowels and
final consonants (U+1160 to U+11FF, U+D7B0 to U+D7FF). One cell: every other code point; a surrogate pair's cells count at its first
character position.
The writer lays out each run of the virtual screen by itself (`VirtualScreen.BeginsRun`; a statement puts each field with one put, so a
field is a run): the run begins at its own column and takes exactly its count of cells. Inside it a wide character takes two cells, and
what follows it stands one cell to the right until a space of the run is left out; a zero-width character takes none, and what follows it
stands one cell to the left until a space is added; a character that does not fit at the end of the run is cut, with everything after it,
and the run is padded with spaces to its column count. So a field of four columns that holds two wide characters and two spaces shows both
characters, and one that holds four wide characters shows two. Fields after it are unaffected, whatever their rendition, because each is
positioned absolutely. A line that holds such a character is drawn whole when a cell of it, or where its runs begin, changes. The editor
moves the cursor by character positions and the writer converts a position to a cell of its run.

A device DISPLAY in screen mode (section 5.4) has no field: what it writes on a line, for as long as nothing else moves the cursor, is one
run that takes as many positions as its characters take cells, so its text is shown whole and the cursor stands after it. A combining
character of such a text has a position of its own, so the cursor stands one cell further right for each.

### 5.7 Trimming and Native AOT

The layer uses `System.Console`, two `LibraryImport` P/Invokes on Windows, a static table and no reflection, so it adds nothing to the
runtime's one feature-switched reflection (`RuntimeFeatures.DynamicProbe`). The process entry names `ProcessTerminal`, so a trimmed program
with no SCREEN SECTION keeps the device layer (the terminals, the writer, the key decoder) and none of the engine, the editor and the
placement, which only generated code of a screen names. Not tested for this design: a Native AOT publish of a program that uses a screen (phase 3 does).

## 6. Testing

### 6.1 Deterministic tests, no terminal

Each layer of section 4 is tested where its rule lives, with the expected value taken from the clause:

| Layer | Test input | Asserts | Covers |
|---|---|---|---|
| `ScreenPlacement` (pure) | a layout, operand values, a terminal size | each field's line, column, visible length, participation; the conditions | sections 2.4 and 2.6, rows U1, U8 |
| `FieldEditor` (pure) | fields and a list of keys | contents, cursor, entered and changed flags, the termination or refusal | section 4.4, AUTO, FULL, REQUIRED, SECURE, rows I2, I3, I8 to I10, U9 |
| `CobolScreen` over a scripted terminal (an `ITerminal` of the test project: a size, a key list, a record of every presented `VirtualScreen`) | a layout, load and store callbacks, keys | the virtual screen after each present (characters, attributes, colors, cursor), the `ScreenOutcome`, the stored values | sections 2.8 and 2.9, BLANK, ERASE, BELL, colors, rows I1, I5, I7, U4 to U7 |
| `VtWriter` | a sequence of virtual screens | its output, interpreted by a small ECMA-48 interpreter of the test project, equals each virtual screen | section 5.3, row I11, I6 |
| `KeyStreamDecoder` | character streams | the key list | section 5.4 |
| Compiled programs, in process, on the three back ends | COBOL source; `RunUnit.Terminal` set to the scripted terminal | data items after ACCEPT, CRT STATUS, CURSOR, the phrase taken, EXCEPTION-STATUS, the presented screens | the binder and the lowering end to end |
| Compiled programs, out of process | COBOL source; standard input as the key stream; `WISEOWL_COBOL_SCREEN_DUMP` | the program's output lines and the dump file | the process entry, `StreamTerminal`, section 5.4 |

The interpreter used for `VtWriter` is the same one the real-terminal tests use (section 6.4), so it is tested against real devices too.

### 6.2 The conformance suite, on Wise Owl COBOL and on GnuCOBOL

The suite already has what a screen test needs (DESIGN-conformance-suite.md section 3.3): a `stdin` file per test, the
`result-lines` comparison for a program that holds a screen statement, and the one-operand result line after `DISPLAY RESULT-GAP`.

- **Input.** A test's `stdin` file is the operator. Both compilers read printable characters and a line end as typing and Enter (GnuCOBOL
  measured in conformance-suite/gnucobol PB9084; Wise Owl by section 5.4). A portable test uses nothing else.
- **Output.** With standard output captured, GnuCOBOL writes its control sequences into it and Wise Owl writes nothing for a screen; under
  `result-lines` both are judged on the result lines alone. No change to the comparison.
- **Terminal size.** A portable test may rely only on sizes every terminal has or lacks: line 1 and column 1 exist, line 0 and column 0
  do not, line 999 does not exist. It may not rely on line 25 or column 81.
- **The profile.** `conformance-suite/adapters/wiseowl.json` claims the module in phase 7 and not before; until then the suite's screen
  tests are not applicable to Wise Owl, as today. Tests of the implementor's choices (function keys, the key table, the dump) are
  implementor-only cases under `conformance-suite/wiseowl/cases/`.

### 6.3 What a portable test can and cannot observe

| Observable through the program, on any conforming compiler | Not observable by an output comparison |
|---|---|
| A data item's value after ACCEPT (TO, USING; the NUMVAL and MOVE transfer; OCCURS correspondence; the initial value passed through unchanged) | What is drawn: characters, position, BLANK, ERASE, every attribute and color, BELL |
| CRT status 0000 and 8000; that a status is set before the phrases run | The cursor's place and visibility; the cursor locator's value after typing (it depends on the implementor's keys) |
| Which of ON EXCEPTION and NOT ON EXCEPTION ran; EXCEPTION-STATUS under TURN, for conditions that do not depend on the terminal's real size | SECURE (no echo); HIGHLIGHT against LOWLIGHT by level |
| That an item at line 0 or line 999 does not participate (its data item is unchanged) | Truncation at the end of a line, a starting column beyond the line (they depend on the size) |
| AUTO through values (`ABCDE` into AUTO fields of 3 and 2 gives `ABC` and `DE`) | FULL and REQUIRED refusing a key (the refusal has no result; only that the ACCEPT did not end) |
| Every syntax rule (a refused program) | Function keys, context-dependent keys, the cursor keys (implementor-defined) |

So the 57 general rules of PB9017 divide into three witness kinds: **shown through the program** (left column; a portable test whose
result line carries the value), **shown on the implementor's screen** (right column; an implementor-only test that reads the dump, counted
for Wise Owl and for no other compiler), and **not observable** (BELL's sound, BLINK's blinking: no test, the row says so). The suite's
obligation table gains the second and third kinds; a row is never counted as shown by a test that only compiles.

### 6.4 Real-terminal tests, a small set per platform

The scripted tests prove the rules; these prove the device layer. Each runs a program in a pseudo-terminal, types into it, feeds
everything the terminal was sent to the ECMA-48 interpreter, and compares the interpreter's grid with the expected screen. Windows: a
pseudoconsole (`CreatePseudoConsole`), whose output is the console host's own re-rendering and not the bytes the program wrote (M2), which
is why the comparison is on the interpreted grid. Linux: a pty that the `script` command of util-linux makes; the shell inside it gives
the pty its size (`stty rows cols`), and a resize is `stty -F` on the pty from outside. The harness asserts that the program never sent a
cursor-position request (M4).

1. A screen with every attribute and two colors is drawn where it should be; a device DISPLAY after it writes at the screen's cursor (rows
   U4 and I13); what is written after the run unit ended stands below the screen.
2. Two fields, text, Tab, text, Enter: the data items, CRT status 0000, the cursor locator.
3. F3 and Page Down: CRT status 1003 and 2002.
4. A CJK character and a combining character in a field: the following field starts at its own column.
5. The window is resized during an ACCEPT: the screen is redrawn; the ACCEPT completes.
6. The program is interrupted during an ACCEPT: the cursor is visible, the rendition reset, the console mode restored.
7. Standard input redirected with standard output a terminal: the screen is drawn and the keys come from the stream.
8. A signal from outside (SIGTERM, SIGHUP, SIGQUIT, SIGINT) ends the program during an ACCEPT, of a screen or of a line: the terminal is as
   after test 6, has its echo and line editing, and the shell sees the end by the signal. Linux only.

They run on the Windows and Linux legs of CI. macOS is section 9, question 3.

The harness is `PseudoTerminal` of the Unit tests: `PseudoConsole` on Windows, over `PseudoConsoleChild` of the shared test code (which
the console runs of the conformance tests use as well), and `PseudoTty` on Linux. A shell runs the program in it and writes
`PROGRAM ENDED` with the exit code after it, at the terminal's cursor, which shows where a terminal that left screen mode stands. Every
wait is bounded by the harness unit.

- `ScreenProgramTerminalTests` compiles COBOL programs and runs each as a process of its own in the pseudo-terminal: tests 1, 2, 3, 7 and 8,
  and one program on pipes with no terminal at all (a carriage return ends its screen ACCEPT the moment it arrives, and the device ACCEPT
  after it reads the next line).
- `PseudoTerminalTests` runs `tests/WiseOwl.Cobol.Tests.TerminalDriver`, which drives the console terminal with no compiler between:
  tests 1, 4, 5, 6, 7 and 8, a device ACCEPT and DISPLAY in screen mode with standard error, a log of device DISPLAY lines that scrolls the
  screen, and keys typed before the program reads them, while its screen shows and before its first screen.

Test 6 runs with the driver, because a test host's process tree ignores the keyboard's interrupt and the driver takes it back (M7); it
shows the cursor and the rendition, and does not read the console mode back. On Windows the blink of test 1 and the combining character
of test 4 are not judged (M8); on Linux both are.

## 7. What claiming the module obliges

**The obligation.** At 2023 and 2014, all of the list: "An implementation shall accept the syntax and provide the functionality for an
optional element only when support for that language element is claimed by the implementor" (§2023:A.4.1), with its rules, exception
conditions and the Annex A.1 items ("The requirements of A.1, Implementor-defined language element list, apply for all supported optional
language elements"), and a statement of the claim ("An implementor's user documentation shall identify optional language elements for which
support is claimed"). At 2002: "all associated syntax and functionality required for that language element shall be implemented", and "the
implementor shall document the processor-dependent language elements for which the implementation claims support" (§2002:3.1.5). There is
no partial claim in either text, so phase 7 claims everything of section 2 or nothing.

**No diagnostic of the refusal remains.** The compiler has no code that says the module is unsupported: the ids COBOL1560 and COBOL1707
are retired and never reused, and the names of EC-SCREEN resolve like any standard exception-name.

**Diagnostics at `--std 85`.** The section and the three statement formats are refused by the version gate of the construct catalogue,
COBOL0900: the rows `screen-section-2002`, `accept-screen-2002`, `display-screen-2002` and `set-screen-attribute-2002`, each accepted at
2002 and refused below it. The binders stand down where a gate refuses (`EditionContext.GateRefuses`), so the section's one report answers
for its entries and for every reference to a screen-name. The CURSOR and CRT STATUS clauses have no row: COBOL-85 reserves neither word,
so `CURSOR IS name` is an implementor-name entry there and `CRT STATUS` is no clause of the paragraph (COBOL1970). The §2023:8.10
context-sensitive words and the words reserved from 2002 are legal user words where the edition leaves them free
(`pb301_screen_words_*`). `INITIALIZE … SCREEN` is gated below 2023 with its clause (`options-initialize-2023`).

**Diagnostics that appear.** One per syntax rule of sections 2.2, 2.3, 2.6, 2.7, 2.8 and SET format 6, each citing the edition's own rule;
the three warnings of section 2.13. The grammar's screen rules lose the over-admissions the declined status excused (the comments in
`CobolScreen.g4` name them) and are re-read against the printed formats of each edition.

**Documentation.**
- `docs/conformance/5/A.4.2.md`: claimed. `docs/conformance/11/2002-DOC-B.3-1.md` and the 26 rows `docs/conformance/14/2014-DOC-A.4.1-n.md`:
  claimed. `docs/conformance/4/SCREEN.md`: deleted, since the facility is no longer a documented non-support.
- `docs/conformance/7/`: determinations for `DOC-A.1-3`, `-4`, `-11`, `-27`, `-41`, `-45`, `-83`, `-91`, `-172`, `-199` (rows I1 to I11),
  and the screen halves of `DOC-A.1-1` and `DOC-A.1-59` (rows I4, I13). Rows I12 and U1 to U12 are section 3 determinations (`D-<KEY>`).
- The user manual: a chapter on screens with the key table, the CRT status values, the three environment variables, the behavior with
  redirected streams, and how a numeric item appears and is keyed (section 2.8, row I4).
- `docs/DESIGN.md` and `docs/DATA_MODEL_DESIGN.md`: the SCREEN SECTION stops being "the one data-division section that is deliberately
  not modelled"; they point here.
- The traceability inventory: the module's rows at each edition move from documented non-support to their tests, by the kinds of 6.3.

**The witnesses of a refusal.** `a42-screen-section-at-85` and the two `pb4890-…-at-85` programs show the gate of the section at
COBOL-85. Each syntax rule of the module has a refused program that expects the rule's own diagnostic (`scr-sr-*` and the older
refusals under `conformance-suite/`). The programs that showed the refusal of the unclaimed module are retired, each with its reason
in the inventory rows it stood for; `python scripts/spec/audit_witness_loss.py --check` accounts for every one.

**Work notes.** PB9017 closes by section 6.3. The GnuCOBOL records PB9066, PB9067, PB9076, PB9084, PB9085 keep their GnuCOBOL findings; their
"Our compiler" paragraphs change from "does not claim" to the test that passes.

## 8. Implementation phases

The module was built in these phases. Through phase 6 the compiler held one construction switch, an internal member read by the funnel
that refused the module; phase 7 deleted both, and the compiler has no switch for the module.

| Phase | Content | Lands with |
|---|---|---|
| 0 Measure | Each row of section 2.14 and row U1 on GnuCOBOL 3.2, 3.3-dev and trunk under a pty; function keys through a pipe; Micro Focus and IBM documentation for the same rows. Findings go into section 2.14 and, where GnuCOBOL is wrong by the clause, the GnuCOBOL register. | the updated table; no code |
| 1 Screen core | `VirtualScreen`, `ScreenFieldSpec`, `ScreenPlacement`, the attribute model, the width table and its generator | unit tests of sections 2.4, 2.6 |
| 2 Editor and engine | `TerminalKey`, `FieldEditor`, `CobolScreen` (`Display`, `Accept`, `SetAttribute`), `ScreenOutcome`, `ITerminal`, `NoTerminal`, the scripted terminal | unit tests of sections 2.8, 2.9, 4.4 |
| 3 Terminal layer | `VtWriter`, `KeyStreamDecoder`, `ConsoleTerminal`, `StreamTerminal`, screen mode for `Console.Out` and `Console.In`, leaving screen mode, `RunUnit.Terminal`, the environment settings, the ECMA-48 interpreter and the pseudo-terminal harness, tests 1 and 4 to 7 of 6.4 through a hand-written C# driver of the engine, a Native AOT publish of that driver | those tests on Windows and Linux |
| 4 Binder | The construction switch; `ScreenSectionBinder` and `ScreenModel`; every syntax rule with its diagnostic at each edition; the SPECIAL-NAMES clauses; the warnings of 2.13; the grammar re-read against the printed formats | negative tests per rule and edition (switch on); the declined witnesses unchanged (switch off) |
| 5 Statements and lowering | The three bound nodes; `ScreenSectionEmitter`, `ScreenStatementEmitter`; CRT status and cursor stores; EC-SCREEN raise sites and phrase selection per edition; OPTIONS INITIALIZE SCREEN; GLOBAL across contained programs; OO definitions | in-process compiled-program tests on csharp, cecil and srm, Debug and Release |
| 6 Suite and devices | The suite's witness kinds of 6.3; the implementor-only cases with the dump; the out-of-process runs; tests 2 and 3 of 6.4 on compiled programs | the suite's own self-tests; the cases, still not applicable to the shipped profile |
| 7 The claim | Delete the switch, the funnel, the two codes, the declined EC row; the construct catalogue rows; the profile claims the module; section 7's documentation, witnesses and inventory rows; this document's status | the whole gate; the suite's screen tests at 2002, 2014, 2023 run on Wise Owl |

The phases are built side by side against the types in `src/WiseOwl.Cobol.Runtime/Screens/` and `Binding/Bound/Screens/ScreenModel.cs`;
5 is complete when 2 and 4 are, 6 when 3 and 5 are, and 7 is last.

**Risks.**

| Risk | Where it shows | Containment |
|---|---|---|
| The device layer misbehaves on a terminal nobody tested (a classic Windows console host, the macOS Terminal, a serial console, `screen`, `tmux`) | phase 3 | Only ECMA-48 sequences every such terminal implements; absolute positioning; the 6.4 set on each platform; `WISEOWL_COBOL_TERMINAL=none` as the user's way out. |
| Replacing `Console.Out` and `Console.In` in screen mode disturbs a host or a library that also writes to the console | phase 3 | Only a process entry installs `ConsoleTerminal` (5.2); the replacement is undone on leaving; a host chooses its own terminal. |
| `System.Console`'s key reading differs between .NET releases or platforms | phase 3, every .NET upgrade | Test 2 and 3 of 6.4 run on each platform at each upgrade; `ITerminal` confines the dependency to one class. |
| The device form of a numeric item (row I4) differs from another compiler's, or its asterisks surprise users (section 11, L2) | phase 0, phase 5, user reports | The form is one row of the implementor-defined table and one derived PICTURE; changing it changes no other layer. The compile-time warning of 2.13; the manual. |
| Row U1 (a group's LINE and COLUMN) is read differently by existing programs | phase 0, phase 1 | Measured before `ScreenPlacement` is written; the choice is one function. |
| The suite's implementor-only screen tests assert our choices as if they were rules | phase 6 | Each such case cites its row of 2.14 and is filed as implementor-only, never as a conformance rule's test. |

## 9. Decisions that are the owner's

Items 1, 4 and 5 are decided. Items 2 and 3 are open, one bare question each, with the design's recommendation.

1. **Dependency.** Decided: the terminal layer is entirely our own code, with no third-party package in `WiseOwl.Cobol.Runtime`
   (section 5.1).
2. **Extensions.** Shall Wise Owl COBOL add the non-standard field forms (`ACCEPT identifier AT …`, `DISPLAY identifier AT …`, the `WITH`
   phrases, `COLOR`, `PROMPT`, `TIME-OUT`) that Micro Focus and GnuCOBOL programs use? Recommendation: not with this module. Claim the
   standard module first; decide each extension afterwards on evidence of a program that needs it, as a registered nonstandard extension.
3. **macOS.** Shall screen handling be claimed on macOS only once the real-terminal set of section 6.4 runs on a macOS CI runner (a
   recurring CI cost)? Recommendation: yes; without a runner, document macOS as untested for screens.
4. **The public claim.** Decided: when phase 7 is green, the conformance statement and the published documentation claim screen handling at
   2002, 2014 and 2023.
5. **Spend.** Decided: the owner approved the implementation.

## 10. Rejected alternatives, in one place

| Alternative | Rejected because | Section |
|---|---|---|
| Claim the module in stages (DISPLAY first, ACCEPT later) | Neither text has a partial claim; at 2002 a subset is an extension, not a claim (§2002:3.1.5) | 1, 7 |
| A record struct per screen record | A screen record is not storage; the content is dead between statements | 3.3 |
| Bind-time expansion into MOVE and device statements | ACCEPT's order of fields is the operator's | 3.3 |
| A delegate per field | Cost grows with OCCURS; two methods with occurrence arguments do not | 3.4 |
| Terminal calls in generated code | Freezes the device protocol into compiled programs | 3.4 |
| Screen-specific editing and de-editing in the runtime | The standard defines both by MOVE and NUMVAL; a second copy is a second rule | 3.1, 4.4 |
| NUMVAL over a numeric item's standard data format | Loses the scale and the sign; contradicts §2023:14.9.1.4 GR20 and §2023:15.67.3 AR1 | 2.8 |
| A numeric field wider than its PICTURE, to hold the separator and sign | The item's character positions place the items after it; the conversion of GR14 is of data, not of layout | 2.8, row I4 |
| A picture-driven field editor | A second implementation of numeric editing; can be added inside `FieldEditor` later | 4.4 |
| `System.Console` alone for output | No attributes beyond color; throws when redirected on Windows; asks the terminal for its cursor on Unix | 5.1 |
| Our own raw-mode input | Platform structures and signals `System.Console` already handles | 5.1 |
| A terminal library, or curses | A dependency or a native library beside every compiled program, for a few hundred lines | 5.1 |
| The alternate screen buffer | The program's device output and last screen would vanish at exit | 5.3 |
| Routing device DISPLAY through a new runtime entry at compile time | Modules compiled without screens would bypass it; replacing the console's writer in screen mode covers every writer | 5.4 |
| Control sequences into a redirected standard output by default | A captured output would hold device bytes; `WISEOWL_COBOL_TERMINAL=vt` asks for them | 5.2 |
| CRT status 8001 for an input that ended | 8001 is inconsistent data; the condition is the implementor's, 9001 | 2.14 I7 |
| A user-reachable switch to try the module early | Accepting the syntax of an unclaimed module | 8 |

## 11. Measured, and not

**Measured for this design** (throwaway probes; .NET 11.0.101; Windows 11 build 26300 and Ubuntu under WSL2):

- **M1.** With standard input and output redirected, Windows: `Console.WindowWidth`, `BufferWidth`, `CursorLeft`, `GetCursorPosition` and
  `SetCursorPosition` throw `IOException` ("The handle is invalid"); Linux: they answer 80, 24, 0 and succeed. On both, `Console.KeyAvailable`
  and `Console.ReadKey` throw `InvalidOperationException` when input is redirected.
- **M2.** In a Windows pseudoconsole of 80 by 24: the three streams are not redirected, the size is 80 by 24, `Console.ReadKey(true)`
  returned `A`, `F1` (for `ESC O P`), `UpArrow` (for `ESC [ A`), `Tab`, a key with `KeyChar` U+4E2D, and `Enter`; `Console.WindowWidth` was
  100 after the pseudoconsole was resized to 100 columns; `ESC [ 2 J` and `ESC [ 3 ; 5 H` written through `Console.Out` were interpreted
  (the text appeared at line 3, column 5) without a call to `SetConsoleMode`. The pseudoconsole's output pipe carried the console host's
  re-rendering of the screen, not the bytes written.
- **M3.** In a Linux pty with `TERM=xterm-256color`: the same six keys decoded the same way, and the width was 100 after the pty was resized.
- **M4.** On Linux `System.Console` wrote `ESC [ ? 1 h ESC =` at its first use and `ESC [ 6 n` (a cursor-position request) for
  `Console.CursorLeft` or `GetCursorPosition`. When the harness did not answer the request, the six following `ReadKey` calls returned
  wrong keys before any key was sent; with the request answered they were right.
- **M5.** `System.Globalization.CharUnicodeInfo` has no member whose name contains "Width".

- **M6.** A process created in a pseudoconsole by a parent whose own standard handles are pipes (a test host) wrote nothing to the
  pseudoconsole until its `STARTUPINFO` named the standard handles (`STARTF_USESTDHANDLES`) and gave none.
- **M7.** A test host's process tree ignores the keyboard's interrupt, and a child inherits that: Control and C typed into the
  pseudoconsole ended the driver only after the driver called `SetConsoleCtrlHandler(NULL, FALSE)`. Then the console terminal's
  `CancelKeyPress` handler ran and the cursor showed again.
- **M8.** The Windows console host keeps a combining character (U+0301) in a cell of its own and writes a line to the pseudoconsole's pipe
  as text, so the pipe cannot show at which column the character after it stands. A CJK character took two cells, as the writer assumes.
- **M9.** In the pseudoconsole, with `Console.Out` and `Console.In` replaced in screen mode (section 5.4): a `Console.Out.Write` drew at
  the virtual screen's cursor, `Console.In.ReadLine` returned the line keyed there (with Backspace), and the next write started on the
  line below. This is L3's point, on Windows.

- **M10.** In a Linux pty, for as long as the process has asked `System.Console` for no key, the terminal is in its line mode: `AB` and
  Enter typed while the driver showed a screen appeared at the terminal's cursor, and the three keys read afterwards were `A`, `B` and a
  line feed that `Console.ReadKey` does not call Enter. After one `Console.KeyAvailable` nothing typed was shown, and Enter was read as
  Enter.

- **M11.** In a Linux pty with .NET 11, a program that registers no signal and waits in `Console.ReadKey` or `Console.In.ReadLine` ends at
  SIGTERM and SIGHUP with no `ProcessExit`, and the terminal keeps `-echo -icanon`; at SIGINT and SIGQUIT, which `System.Console` watches, it
  is restored. With a `PosixSignalRegistration` for the signal it is restored at all four, and the status is 128 and the signal's number. A
  SIGHUP that the process was started to ignore stayed ignored, and the handler did not run.
- **M11.** In a Linux pty: `stty -F` on the pty from outside changed `Console.WindowHeight` and `Console.WindowWidth` between two keys;
  the character U+0003 written to the pty ran `Console.CancelKeyPress`; `ESC O R` and `ESC [ 6 ~` were read as F3 and Page Down, as in
  the Windows pseudoconsole; and with `Console.Out`, `Console.Error` and `Console.In` replaced in screen mode a line was written, read
  with Backspace and written again as in M9. This is L3's point, on Linux.
- **M12.** Sixty device DISPLAY lines from line 2 of a pty of 24 by 80, which scroll the screen 38 times: the terminal was sent 2,446
  bytes in all, with two erases of the display, both before the first line.

**Not measured, and marked as such where used:** macOS; a Native AOT publish; a classic Windows console host without virtual terminal
processing; `tmux`, `screen` and serial consoles; GnuCOBOL's and Micro Focus's behavior for the rows of section 2.14 other than those a
kb/Work note names (the numbers 2001, 2002 and 2005 and the handling of a numeric field are recalled, not measured); the licences of the
libraries of section 5.1; whether the Linux leg of CI has the `script` command (it is in the essential package `bsdutils` of Ubuntu).

**Least sure.**

- **L1. A group's LINE and COLUMN (row U1).** The text says a LINE clause "establishes the starting coordinates for a screen item" (§2023:13.18.35.4 GR10), groups included, and gives one hierarchy rule, and the two readings
  place items differently. The design takes the reading under which `01 G LINE 5.` is usable; phase 0 measures what existing compilers do.
- **L2. How a numeric item appears (row I4).** The transfer itself is settled by the text (section 2.8). The device form is the
  implementor's, and this one is chosen, not measured: no other compiler's form was looked at. It has two costs: a `9(3)V99` item shows
  `12.50` where its stored digits are `01250`, on DISPLAY as well as ACCEPT, and a value that fills the integer positions shows asterisks.
  The alternatives are digits alone (then an edited field is read without its scale) and a wider field (then the layout is not the
  PICTURE's). Phase 0 measures GnuCOBOL and Micro Focus on this point before phase 4 fixes the form. Two points here are not checked
  against the text: that a numeric-edited PICTURE can hold characters NUMVAL-C refuses (which is why its unchanged field is transferred
  from the de-edited value), and that NUMVAL-C reads every form the device item writes, in each of the three editions.
- **L3. Replacing the console's writer and reader in screen mode (section 5.4).** It keeps one rule for device output, but it is the part
  with the most interaction with code we do not own. The pseudo-terminal tests exercise it on Windows and on Linux (M9, M11); macOS is
  not measured.
- **L4. The cost of phase 3.** The device layer is small, but its tests need a pseudo-terminal harness for each system, new test
  infrastructure that this module and the console runs of the conformance tests use. It exists for Windows and Linux (section 6.4).
