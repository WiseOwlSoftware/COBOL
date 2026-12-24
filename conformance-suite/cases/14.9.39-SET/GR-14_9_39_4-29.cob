      *>--- conformance-case
      *> id: GR-14_9_39_4-29
      *> rules: [GR-14.9.39.4-29]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR29 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.39.4 GR29) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS DYNAMIC CAPACITY IN ELEM-CAP
                FROM 1 TO 10.
       01 SHOW-CAP PIC 99.
       01  SHOW-CAP-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BND-1.
           DISPLAY "EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           SET ELEM-CAP TO 4
           SET ELEM-CAP TO 7 / 2
           MOVE ELEM-CAP TO SHOW-CAP
           MOVE SHOW-CAP TO SHOW-CAP-E
           DISPLAY SHOW-CAP-E
           STOP RUN.
