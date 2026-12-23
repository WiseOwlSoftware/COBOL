*>--- conformance-case
*> id: pb7724-same-as-table-element-unsubscripted
*> rules: [SR-13.18.49.3-1]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724SM.
      *> 13.18.49.3 SR1: "Data-name-1 shall not be subject to any OCCURS clauses."  At COBOL-2014
      *> the rule reads "Data-name-1 shall not be subscripted" (13.18.49.2 SR1), and L cannot be
      *> named without a subscript (8.4.1.2.2 SR5), so L is no data-name-1 there either.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H OCCURS 2.
             10 L PIC X(3).
       01 Y SAME AS L.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
