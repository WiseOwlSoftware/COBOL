      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-2
      *> rules: [2002-SR-8.3.1.1.1-2, 2014-SR-8.3.1.1.1-2,
      *>    2014-SR-8.3.1.1.1-p3, 2014-SR-8.3.1.1.1.13-p1,
      *>    2002-SR-8.3.1.1.1.13-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SR2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLPARA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-X PIC X(3) VALUE "ABC".
       77 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM 05
           PERFORM 77
           DISPLAY WS-X
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       05.
           DISPLAY "PARA 05"
           ADD 1 TO WS-N.
       77.
           DISPLAY "PARA 77"
           ADD 2 TO WS-N.
