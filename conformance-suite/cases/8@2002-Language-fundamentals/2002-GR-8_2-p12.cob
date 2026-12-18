      *>--- conformance-case
      *> id: 2002-GR-8_2-p12
      *> rules: [2002-GR-8.2-p12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p12 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. LOCOBJ
           COLLATING SEQUENCE FOR NATIONAL IS LOC-N.
       SPECIAL-NAMES.
           ALPHABET LOC-N FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC N(3) USAGE NATIONAL VALUE N"ABC".
       PROCEDURE DIVISION.
           IF WS-A = WS-N
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
