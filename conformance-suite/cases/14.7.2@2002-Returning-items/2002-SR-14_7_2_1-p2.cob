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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PT TYPEDEF STRONG GLOBAL.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 RES TYPE T-PT.
       PROCEDURE DIVISION.
           CALL "MAKEPT" RETURNING RES
           DISPLAY PX OF RES " " PY OF RES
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
