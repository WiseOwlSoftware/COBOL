      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_2
      *> rules: [2002-SR-8.3.1.1.1-L3.2, 2014-SR-8.3.1.1.1-L3.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SRL3.2 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(5) EXTERNAL AS "SHAREDX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-A
           CALL "INNERP"
           DISPLAY WS-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B PIC X(5) EXTERNAL AS "SHAREDX".
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY WS-B
           MOVE "WORLD" TO WS-B
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
