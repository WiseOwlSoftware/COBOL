      *>--- conformance-case
      *> id: 2002-GR-8_1-p1
      *> rules: [2002-GR-8.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ISO-ALPHA.
       SPECIAL-NAMES.
           ALPHABET ISO-ALPHA IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A  PIC X VALUE "A".
       01 WS-B  PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A < WS-B
               DISPLAY "A BEFORE B"
           ELSE
               DISPLAY "B BEFORE A"
           END-IF
           STOP RUN.
