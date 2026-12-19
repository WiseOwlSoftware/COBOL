      *>--- conformance-case
      *> id: 2002-SR-8_3_2-4-legal
      *> rules: [2002-SR-8.3.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.2 SR4 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC 9 OCCURS 3 TIMES.
       01 STR PIC XXXXXX VALUE "abcdef".
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO ELT (1)
           MOVE 2 TO ELT (2)
           MOVE 3 TO ELT (3)
           COMPUTE N = (ELT (1) + ELT (2)) * ELT (3)
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY STR (2:3)
           DISPLAY FUNCTION UPPER-CASE (STR (1:2))
           IF (N = 9) AND (ELT (2) = 2)
               DISPLAY "OK"
           ELSE
               DISPLAY "NG"
           END-IF
           STOP RUN.
