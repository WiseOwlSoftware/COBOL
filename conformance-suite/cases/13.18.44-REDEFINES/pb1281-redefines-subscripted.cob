      *>--- conformance-case
      *> id: pb1281-redefines-subscripted
      *> rules: [SR-13.18.44.3-5, 2014-SR-13.18.44.2-5,
      *>    2002-SR-13.16.42.2-6, 1985-SR-VI.5.10.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_item_inside_a_table_unsubscripted
      *> source-format: fixed
      *>---
      *> kb/Work PB1281 - ISO 13.18.44.3 SR5: "data-name-2 may be subordinate to an item whose data description
      *> entry contains an OCCURS clause. In this case, the reference to data-name-2 in the REDEFINES clause shall
      *> not be subscripted." cite.py: OK 13.18.44.3 5). Refused by the one data-name-n shape screen, quoting SR5
      *> (it used to fall to COBOL1654 "names no preceding entry" on the glued text A(1)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1281SUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E OCCURS 3 TIMES.
           10 A PIC X(4) VALUE "ABCD".
<<         10 B REDEFINES A (1) PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY B (1).
           STOP RUN.
