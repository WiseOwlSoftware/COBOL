      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p1
      *> rules: [2002-GR-8.8.4.1.1.6.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.6.2 p1 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRUNC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "ABC".
       01 B PIC X(3) VALUE "ABC".
       01 C PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
           IF A = B
               DISPLAY "EQ1"
           ELSE
               DISPLAY "NE1"
           END-IF
           IF C = " "
               DISPLAY "EQ2"
           ELSE
               DISPLAY "NE2"
           END-IF
           STOP RUN.
