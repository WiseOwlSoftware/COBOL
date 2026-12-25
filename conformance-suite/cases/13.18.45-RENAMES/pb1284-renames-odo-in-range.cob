      *>--- conformance-case
      *> id: pb1284-renames-odo-in-range
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8,
      *>    2002-SR-13.16.43.2-7, 1985-SR-VI.5.11.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1284-renames-odo-in-range-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR8: "None of the items within the range,
      * including data-name-2 and data-name-3, if specified, shall be of
      * class object, message-tag, or pointer, a strongly-typed group
      * item, an item subordinate to a strongly-typed group item, a
      * variable-length data item, or an occurs-depending table."
      * (§2002:13.16.43.2 SR7 and §2014:13.18.45.2 SR8 say the same of the
      * classes and items of their editions.)
      * This leg: the range includes an occurs-depending table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 G.
             10 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
<<     66 X2 RENAMES A THRU G.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE".
           STOP RUN.
