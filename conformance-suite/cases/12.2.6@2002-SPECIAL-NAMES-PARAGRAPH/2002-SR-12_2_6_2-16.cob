      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-16
      *> rules: [2002-SR-12.2.6.2-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR16 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.8.4.1.1: "A relation condition shall contain at least one
      *> reference to an operand that is not a literal"; IF SYM-A = "A"
      *> compares a figurative constant with a literal; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMPAIR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC FOR ALPHANUMERIC IS STANDARD-1
           SYMBOLIC CHARACTERS ALPHANUMERIC
               SYM-A SYM-B SYM-C ARE 66 67 68 IN ASC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X(3) VALUE SPACES.
       01 WS-A PIC X VALUE SPACE.
       01 WS-B PIC X VALUE SPACE.
       01 WS-C PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           MOVE SYM-A TO WS-A
           MOVE SYM-B TO WS-B
           MOVE SYM-C TO WS-C
           STRING SYM-C SYM-B SYM-A DELIMITED BY SIZE
               INTO WS-STR
           END-STRING
           DISPLAY WS-A WS-B WS-C
           DISPLAY WS-STR
           IF WS-A = "A" AND WS-C = "C"
               DISPLAY "PAIRED BY POSITION"
           ELSE
               DISPLAY "NOT PAIRED"
           END-IF
           STOP RUN.
