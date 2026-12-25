*>--- conformance-case
*> id: pb1284-renames-dynamic-in-range
*> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb1284-renames-dynamic-in-range-ok
*> requires: [A.4.5]
*> source-format: free
*>---
      *> §2023:13.18.45.3 SR8: "None of the items within the range,
      *> including data-name-2 and data-name-3, if specified, shall be of
      *> class object, message-tag, or pointer, a strongly-typed group
      *> item, an item subordinate to a strongly-typed group item, a
      *> variable-length data item, or an occurs-depending table."
      *> (§2002:13.16.43.2 SR7 and §2014:13.18.45.2 SR8 say the same of the
      *> classes and items of their editions.)
      *> This leg: a variable-length data item (a dynamic-length elementary
      *> item) lies in the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 D PIC X DYNAMIC LENGTH.
          05 C PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU C. *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
