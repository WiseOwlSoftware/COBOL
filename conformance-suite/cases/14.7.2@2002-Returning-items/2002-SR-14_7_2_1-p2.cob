      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p2
      *> rules: [2002-SR-14.7.2.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.1 p2 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. Line
      *> 11 DISPLAYs PX OF RES and PY OF RES, both PIC 9(3), so their
      *> device form is the implementor's choice; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PT TYPEDEF STRONG GLOBAL.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 RES TYPE T-PT.
       01 OX PIC X(3).
       01 OY PIC X(3).
       PROCEDURE DIVISION.
           CALL "MAKEPT" RETURNING RES
           MOVE PX OF RES TO OX
           MOVE PY OF RES TO OY
           DISPLAY OX " " OY
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAKEPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R TYPE T-PT.
       PROCEDURE DIVISION RETURNING R.
           MOVE 12 TO PX OF R
           MOVE 345 TO PY OF R
           GOBACK.
       END PROGRAM MAKEPT.
       END PROGRAM OUTERP.
