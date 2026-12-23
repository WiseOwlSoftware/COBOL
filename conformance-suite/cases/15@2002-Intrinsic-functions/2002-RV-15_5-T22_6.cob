      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_6
      *> rules: [2002-RV-15.5-T22.6, 2014-RV-15.6-T22.6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 6 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4).
       01 C PIC 1(8).
       01 B-X PIC X(4).
       01 C-X PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 4) TO B
           MOVE B TO B-X
           DISPLAY B-X
           MOVE FUNCTION BOOLEAN-OF-INTEGER(200, 8) TO C
           MOVE C TO C-X
           DISPLAY C-X
           STOP RUN.
