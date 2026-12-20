      *>--- conformance-case
      *> id: SR-8_3_5-5
      *> rules: [SR-8.3.5-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.5 SR5 (Lexical elements). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITDELIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(2).
       01 WS-B PIC X(3).
       PROCEDURE DIVISION.
           MOVE 'AB' TO WS-A.
           DISPLAY WS-A.
           DISPLAY "CD".
           DISPLAY 'E', "F".
           DISPLAY FUNCTION UPPER-CASE('gh').
           MOVE 'I"J' TO WS-B.
           DISPLAY WS-B.
           IF X"41" = X'41'
               DISPLAY "HEX-EQ"
           ELSE
               DISPLAY "HEX-NE"
           END-IF.
           STOP RUN.
