      *>--- conformance-case
      *> id: pb5171-special-names-out-of-order-85-control
      *> rules: [1985-FMT-VI.4.5.2, 1985-SR-IV.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5171-special-names-out-of-order-85: both
      *> CLASS clauses stand before the CURRENCY SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171OO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS NATIVE
           CLASS VOWEL IS "AEIOU"
           CLASS DIGIT IS "0" THRU "9"
           CURRENCY SIGN IS "L".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-ITEM IS VOWEL DISPLAY "VOWEL".
           STOP RUN.
