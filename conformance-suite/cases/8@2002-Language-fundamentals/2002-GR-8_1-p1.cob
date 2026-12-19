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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: The
      *> character set concepts in COBOL are the computer's coded
      *> character set, the COBOL character repertoire, and alphabets;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 WS-DIGIT PIC X VALUE "1".
       01 WS-UPPER PIC X VALUE "A".
       01 WS-LOWER PIC X VALUE "a".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-DIGIT < WS-UPPER
               DISPLAY "DIGIT BEFORE UPPER"
           ELSE
               DISPLAY "UPPER BEFORE DIGIT"
           END-IF
           IF WS-UPPER < WS-LOWER
               DISPLAY "UPPER BEFORE LOWER"
           ELSE
               DISPLAY "LOWER BEFORE UPPER"
           END-IF
           STOP RUN.
