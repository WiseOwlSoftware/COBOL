      *>--- conformance-case
      *> id: 2002-SR-12_2_2-1-legal
      *> rules: [2002-SR-12.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR1 (Configuration section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERPGM"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "AEIOU".
       PROCEDURE DIVISION.
           IF WS-TEXT IS VOWEL
               DISPLAY "VOWEL OK"
           ELSE
               DISPLAY "NOT VOWEL"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
