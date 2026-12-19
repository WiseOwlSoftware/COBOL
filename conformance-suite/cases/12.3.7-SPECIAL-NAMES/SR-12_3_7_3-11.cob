      *>--- conformance-case
      *> id: SR-12_3_7_3-11
      *> rules: [SR-12.3.7.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR11 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.8.4.4.4 GR3f) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNLIT2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A IS 66
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-1 PIC X(3) VALUE "AEI".
       01 W-2 PIC X(3) VALUE "ABE".
       PROCEDURE DIVISION.
           IF W-1 IS VOWEL
               DISPLAY "W1 VOWEL"
           ELSE
               DISPLAY "W1 NOT VOWEL"
           END-IF
           IF W-2 IS VOWEL
               DISPLAY "W2 VOWEL"
           ELSE
               DISPLAY "W2 NOT VOWEL"
           END-IF
           STOP RUN.
