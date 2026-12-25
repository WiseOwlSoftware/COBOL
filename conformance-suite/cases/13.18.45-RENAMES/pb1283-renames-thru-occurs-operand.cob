      *>--- conformance-case
      *> id: pb1283-renames-thru-occurs-operand
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1283-renames-occurs-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR3 (§2014:13.18.45.2 SR3): "Data-name-1,
      *> data-name-2 and data-name-3 shall not be subject to any OCCURS
      *> clauses." C, the last item of the range, has an OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 B PIC X VALUE "C".
          05 C PIC X OCCURS 3 VALUE "D".
<<     66 X1 RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
