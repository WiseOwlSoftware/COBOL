      *>--- conformance-case
      *> id: pb1283-renames-thru-precedes
      *> rules: [SR-13.18.45.3-11, 2014-SR-13.18.45.2-11,
      *>    2002-SR-13.16.43.2-10, 1985-SR-VI.5.11.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1283-renames-thru-precedes-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR11: "The beginning of the storage area
      * described by data-name-3 shall not precede the beginning of the
      * storage area described by data-name-2. The end of the storage area
      * described by data-name-3 shall follow the end of the storage area
      * described by data-name-2." (§2002:13.16.43.2 SR10 and
      * §2014:13.18.45.2 SR11 say the same.)
      * This leg: data-name-3 G begins before data-name-2 B (and ends
      * after it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
             10 D PIC X(2) VALUE "GH".
          05 C PIC X(2) VALUE "EF".
<<     66 X1 RENAMES B THRU G.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
