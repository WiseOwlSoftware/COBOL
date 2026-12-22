      *>--- conformance-case
      *> id: GR-12_3_7_4-1
      *> rules: [GR-12.3.7.4-1, GR-12.3.7.1-p1, GR-12.3.1-p1,
      *>    SR-8.4.6.1-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR1 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.7.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS "A" "E" "I" "O" "U"
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "E".
       01 WS-B PIC X VALUE "B".
       01 WS-E PIC Z9,99.
       PROCEDURE DIVISION.
           IF WS-A IS VOWEL
               DISPLAY "A IS VOWEL"
           ELSE
               DISPLAY "A NOT VOWEL"
           END-IF
           IF WS-B IS VOWEL
               DISPLAY "B IS VOWEL"
           ELSE
               DISPLAY "B NOT VOWEL"
           END-IF
           MOVE 12,5 TO WS-E
           DISPLAY WS-E
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
