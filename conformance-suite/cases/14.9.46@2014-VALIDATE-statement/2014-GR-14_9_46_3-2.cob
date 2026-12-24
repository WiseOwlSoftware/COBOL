      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-2
      *> rules: [2014-GR-14.9.46.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR2 (VALIDATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K1P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT TYPEDEF STRONG.
           05  A   PIC 9.
           05  OBJ USAGE OBJECT REFERENCE.
       01  R TYPE TT.
       01  ST PIC X VAL-STATUS "E" WHEN ERROR FOR R
                    VAL-STATUS "V" WHEN NO ERROR FOR R.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION. USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       DP. DISPLAY "D " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       M SECTION.
       M1.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 1 TO A
           VALIDATE R
           DISPLAY "[" ST "]"
           STOP RUN.
