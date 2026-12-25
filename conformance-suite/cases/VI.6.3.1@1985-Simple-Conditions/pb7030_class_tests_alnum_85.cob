      *>--- conformance-case
      *> id: pb7030_class_tests_alnum_85
      *> rules: [1985-GR-VI.6.3.1.2-p6, 1985-GR-VI.6.3.1.2-p7,
      *>     1985-GR-VI.6.3.1.2-p8, 1985-SR-VI.6.3.1.2-p9,
      *>    1985-GR-III.2-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2 p6, p7, p8 - the ALPHABETIC, ALPHABETIC-LOWER
      *> and ALPHABETIC-UPPER tests apply to a data item that is not
      *> numeric; the result is true when the content is entirely
      *> alphabetic characters (either case and space), entirely
      *> lowercase and space, entirely uppercase and space.
      *> §1985:VI.6.3.1.2 p9 - the class-name-1 test must not be used
      *> with a numeric item; the VOWEL test (VOWEL names AEIOU in
      *> SPECIAL-NAMES) is used on alphanumeric items only, and by
      *> §1985:VI.6.3.1.2 GR5 it is true only when every character is
      *> in the class.
      *> Contents: A1 "ab c" (alphabetic, lower), A2 "AB C" (alphabetic,
      *> upper), A3 "aB c" (alphabetic only), A4 "ab1c" (none), A5
      *> "AEIO" (class VOWEL).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030C1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS "A" "E" "I" "O" "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(4) VALUE "ab c".
       01  A2 PIC X(4) VALUE "AB C".
       01  A3 PIC X(4) VALUE "aB c".
       01  A4 PIC X(4) VALUE "ab1c".
       01  A5 PIC X(4) VALUE "AEIO".
       PROCEDURE DIVISION.
       P1.
           IF A1 IS ALPHABETIC DISPLAY "A1 ALPHA" ELSE DISPLAY "A1 NOT".
           IF A1 IS ALPHABETIC-LOWER DISPLAY "A1 LOWER"
              ELSE DISPLAY "A1 NOT LOWER".
           IF A1 IS ALPHABETIC-UPPER DISPLAY "A1 UPPER"
              ELSE DISPLAY "A1 NOT UPPER".
           IF A2 IS ALPHABETIC-UPPER DISPLAY "A2 UPPER"
              ELSE DISPLAY "A2 NOT UPPER".
           IF A2 IS ALPHABETIC-LOWER DISPLAY "A2 LOWER"
              ELSE DISPLAY "A2 NOT LOWER".
           IF A3 IS ALPHABETIC DISPLAY "A3 ALPHA" ELSE DISPLAY "A3 NOT".
           IF A3 IS ALPHABETIC-LOWER DISPLAY "A3 LOWER"
              ELSE DISPLAY "A3 NOT LOWER".
           IF A3 IS ALPHABETIC-UPPER DISPLAY "A3 UPPER"
              ELSE DISPLAY "A3 NOT UPPER".
           IF A4 IS NOT ALPHABETIC DISPLAY "A4 NOT ALPHA"
              ELSE DISPLAY "A4 ALPHA".
           IF A5 IS VOWEL DISPLAY "A5 VOWEL" ELSE DISPLAY "A5 NOT".
           IF A1 IS VOWEL DISPLAY "A1 VOWEL" ELSE DISPLAY "A1 NOT".
           IF A1 IS NOT VOWEL DISPLAY "A1 NOT VOWEL"
              ELSE DISPLAY "A1 VOWEL".
           STOP RUN.
