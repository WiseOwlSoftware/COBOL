      *>--- conformance-case
      *> id: 2002-RV-15_65-T1_1-2
      *> rules: [2002-RV-15.65-T1.1, 2014-RV-15.6-T22.88,
      *>    2014-RV-15.73-T1.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.65 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.65 Table 1 row 1: alphabetic argument, alphanumeric function type.
      *> Table 17 (§2002:14.8.24.2): an alphanumeric sender may move to a numeric
      *> receiver, an alphabetic or national one may not, so the MOVE is legal only
      *> if the REVERSE reference is alphanumeric. That MOVE is not executed: CBA is
      *> no content of a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A   PIC A(3) VALUE "ABC".
       01 WS-N   PIC 9(3).
       01 WS-X   PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           IF WS-X NOT = SPACES
               MOVE FUNCTION REVERSE (WS-A) TO WS-N
           END-IF
           MOVE FUNCTION REVERSE (WS-A) TO WS-X
           DISPLAY "[" WS-X "]"
           STOP RUN.
