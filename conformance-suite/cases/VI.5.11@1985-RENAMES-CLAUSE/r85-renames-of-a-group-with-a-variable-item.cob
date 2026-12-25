      *>--- conformance-case
      *> id: r85-renames-of-a-group-with-a-variable-item
      *> rules: [1985-SR-VI.5.11.3-6, SR-13.18.45.3-8,
      *>    2014-SR-13.18.45.2-8, 2002-SR-13.16.43.2-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-renames-range-with-variable-occurrence-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.3 SR6: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, can be
      *> variable occurrence data items." The entry has no
      *> data-name-3: its range is the group G, which holds T, a
      *> variable occurrence data item. (§2023:13.18.45.3 SR8: "None of
      *> the items within the range" shall be "an occurs-depending
      *> table"; §2014:13.18.45.2 SR8 says the same, and
      *> §2002:13.16.43.2 SR7 has "a variable-occurrence data item".)
      *> Fails if the compiler looks at the range only where THRU is
      *> written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RGV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
           05  G.
               10  T PIC X OCCURS 1 TO 3 DEPENDING ON N.
<<     66  X1 RENAMES G.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1.
           STOP RUN.
