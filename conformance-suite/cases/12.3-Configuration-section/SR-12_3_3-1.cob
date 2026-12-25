      *>--- conformance-case
      *> id: SR-12_3_3-1
      *> rules: [SR-12.3.3-1, 2014-GR-12.3.3-1, GR-12.3.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.3 SR1 (Configuration section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           IF X IS VOWEL
               DISPLAY "OUTER A VOWEL"
           ELSE
               DISPLAY "OUTER A NOT VOWEL"
           END-IF
           CALL "INNER"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "E".
       01 C PIC X VALUE "B".
       PROCEDURE DIVISION.
           IF W IS VOWEL
               DISPLAY "INNER E VOWEL"
           ELSE
               DISPLAY "INNER E NOT VOWEL"
           END-IF
           IF C IS VOWEL
               DISPLAY "INNER B VOWEL"
           ELSE
               DISPLAY "INNER B NOT VOWEL"
           END-IF
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
