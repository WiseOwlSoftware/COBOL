      *>--- conformance-case
      *> id: SR-8_3_2_2-L3_2
      *> rules: [SR-8.3.2.2-L3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.2 SRL3.2 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * Two separately compiled programs that share one external item
      * through the AS phrase of the EXTERNAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A IS EXTERNAL AS "SHAREDX" PIC X(5).
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-A
           CALL "SUBP"
           DISPLAY WS-A
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B IS EXTERNAL AS "SHAREDX" PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY WS-B
           MOVE "WORLD" TO WS-B
           GOBACK.
       END PROGRAM SUBP.
