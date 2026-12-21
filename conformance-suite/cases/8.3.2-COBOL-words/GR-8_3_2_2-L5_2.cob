      *>--- conformance-case
      *> id: GR-8_3_2_2-L5_2
      *> rules: [GR-8.3.2.2-L5.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 GRL5.2 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.3.2.2 GRL5.2a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(2) VALUE 0.
       01  WS-VAL-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "subprg" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "VAL=" WS-VAL-E
           CALL "SUBPRG" USING WS-VAL
           MOVE WS-VAL TO WS-VAL-E
           DISPLAY "VAL=" WS-VAL-E
           STOP RUN.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SubPrg.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-VAL PIC 9(2).
       PROCEDURE DIVISION USING LK-VAL.
           ADD 5 TO LK-VAL
           DISPLAY "IN SUBPRG"
           GOBACK.
       END PROGRAM SUBPRG.
