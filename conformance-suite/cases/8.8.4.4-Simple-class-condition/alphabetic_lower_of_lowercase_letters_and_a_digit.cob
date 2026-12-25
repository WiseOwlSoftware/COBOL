      *>--- conformance-case
      *> id: alphabetic_lower_of_lowercase_letters_and_a_digit
      *> rules: [2002-GR-8.8.4.1.3.3-2, 2014-GR-8.8.4.1.3.3-3,
      *>    GR-8.8.4.4.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.4 GR3 c (§2002:8.8.4.1.3.3 GR2 c,
      *> §2014:8.8.4.1.3.3 GR3 c): with no locale in effect for
      *> character classification, ALPHABETIC-LOWER is true if the
      *> content "consists only of a combination of the lowercase
      *> letters" a to z and space; with one, only of characters that
      *> its LC_CTYPE has as lowercase alphabetic. No locale has a
      *> digit among those and each has a to z (ISO/IEC 9945 clause 7,
      *> §2014:8.2). The digit is the only fault of "a1c": the
      *> condition is false. It is true of "abc". The first program
      *> takes the classification of the system default locale, the
      *> second has no locale. Fails if the test looks only for
      *> uppercase letters, or compares the content with its
      *> lower-case form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWDIG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(3).
       01  U PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LOCALE"
           MOVE "a1c" TO T
           MOVE N"a1c" TO U
           PERFORM SHOW-LOWER
           MOVE "abc" TO T
           MOVE N"abc" TO U
           PERFORM SHOW-LOWER
           CALL "LOWDIG2"
           STOP RUN.
       SHOW-LOWER.
           IF T IS ALPHABETIC-LOWER
               DISPLAY "X LOWER"
           ELSE
               DISPLAY "X NOT LOWER"
           END-IF
           IF U IS ALPHABETIC-LOWER
               DISPLAY "N LOWER"
           ELSE
               DISPLAY "N NOT LOWER"
           END-IF.
       END PROGRAM LOWDIG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWDIG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(3).
       01  U PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO LOCALE"
           MOVE "a1c" TO T
           MOVE N"a1c" TO U
           PERFORM SHOW-LOWER
           MOVE "abc" TO T
           MOVE N"abc" TO U
           PERFORM SHOW-LOWER
           EXIT PROGRAM.
       SHOW-LOWER.
           IF T IS ALPHABETIC-LOWER
               DISPLAY "X LOWER"
           ELSE
               DISPLAY "X NOT LOWER"
           END-IF
           IF U IS ALPHABETIC-LOWER
               DISPLAY "N LOWER"
           ELSE
               DISPLAY "N NOT LOWER"
           END-IF.
       END PROGRAM LOWDIG2.
