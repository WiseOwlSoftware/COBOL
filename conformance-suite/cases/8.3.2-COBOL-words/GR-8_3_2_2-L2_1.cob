      *>--- conformance-case
      *> id: GR-8_3_2_2-L2_1
      *> rules: [GR-8.3.2.2-L2.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.2 GRL2.1 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.3.2.2 GRL2.1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER-PROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           CALL "OTHER-PROG"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM OUTER-PROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OTHER-PROG.
       PROCEDURE DIVISION.
           DISPLAY "OTHER"
           GOBACK.
       END PROGRAM OTHER-PROG.
