      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p5
      *> rules: [2002-SR-8.4.5-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p5 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXDIG IS "0123456789ABCDEF".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W0 PIC X(2) VALUE "0F".
       PROCEDURE DIVISION.
           IF W0 IS HEXDIG
               DISPLAY "OUTER HEX"
           ELSE
               DISPLAY "OUTER NOT HEX"
           END-IF
           CALL "INNERP"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4) VALUE "1A9F".
       01 W2 PIC X(4) VALUE "1G9F".
       PROCEDURE DIVISION.
           IF W1 IS HEXDIG
               DISPLAY "W1 HEX"
           ELSE
               DISPLAY "W1 NOT HEX"
           END-IF
           IF W2 IS HEXDIG
               DISPLAY "W2 HEX"
           ELSE
               DISPLAY "W2 NOT HEX"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
