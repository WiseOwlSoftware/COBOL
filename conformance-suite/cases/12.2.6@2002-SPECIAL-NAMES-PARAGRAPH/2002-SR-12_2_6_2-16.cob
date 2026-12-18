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
      *> from the audit's draft, confirmed by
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
       01 WS-STR PIC X(3).
       PROCEDURE DIVISION.
           STRING SYM-C SYM-B SYM-A DELIMITED BY SIZE
               INTO WS-STR
           END-STRING
           DISPLAY SYM-A SYM-B SYM-C
           DISPLAY WS-STR
           IF SYM-A = "A" AND SYM-C = "C"
               DISPLAY "PAIRED BY POSITION"
           ELSE
               DISPLAY "NOT PAIRED"
           END-IF
           STOP RUN.
