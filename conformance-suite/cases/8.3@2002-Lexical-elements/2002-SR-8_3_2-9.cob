      *>--- conformance-case
      *> id: 2002-SR-8_3_2-9
      *> rules: [2002-SR-8.3.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.2 SR9 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3).
       01 WS-Y PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE " AB" TO WS-X.
           DISPLAY "[" WS-X "]".
           IF WS-X ( 1 : 1 ) = SPACE
               DISPLAY "LEADING SPACE KEPT"
           ELSE
               DISPLAY "LEADING SPACE LOST"
           END-IF.
           MOVE WS-X ( 2 : 2 ) TO WS-Y.
           DISPLAY "[" WS-Y "]".
           STOP RUN.
