      *>--- conformance-case
      *> id: SR-13_18_62_3-8
      *> rules: [SR-13.18.62.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR8 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * VALIDATE-STATUS ON A GLOBAL SUBJECT FOR A GLOBAL ITEM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSGLOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA GLOBAL.
          05 WS-NUM PIC 9(3).
       01 WS-STATUS GLOBAL.
          05 WS-FMT-ERR PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
             FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO WS-FMT-ERR
           MOVE "AB1" TO WS-DATA
           VALIDATE WS-DATA
           DISPLAY WS-FMT-ERR
           CALL "VSINNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSINNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY WS-FMT-ERR
           EXIT PROGRAM.
       END PROGRAM VSINNER.
       END PROGRAM VSGLOB.
