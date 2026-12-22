      *>--- conformance-case
      *> id: SR-8_4_6_3-1
      *> rules: [SR-8.4.6.3-1, SR-10.4-p4, SR-8.4.6.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.3 SR1 (Scope of names). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9(2) VALUE 5.
       01  WS-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "INNERP" USING WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "BACK IN OUTER " WS-COUNT-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-COUNT PIC 9(2).
       PROCEDURE DIVISION USING LK-COUNT.
           DISPLAY "IN INNER"
           ADD 1 TO LK-COUNT
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
