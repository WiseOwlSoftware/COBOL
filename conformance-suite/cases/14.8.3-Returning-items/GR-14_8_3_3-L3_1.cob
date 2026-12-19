      *>--- conformance-case
      *> id: GR-14_8_3_3-L3_1
      *> rules: [GR-14.8.3.3-L3.1]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.3.3 GRL3.1 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PICTURE 9(5).99 LOCALE SIZE 20.
       PROCEDURE DIVISION.
           CALL "SUBPRG" RETURNING WS-R
           DISPLAY "RETURNED"
           STOP RUN.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PICTURE 9(5).99 LOCALE SIZE 20.
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE 123.45 TO LS-R
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUBPRG.
