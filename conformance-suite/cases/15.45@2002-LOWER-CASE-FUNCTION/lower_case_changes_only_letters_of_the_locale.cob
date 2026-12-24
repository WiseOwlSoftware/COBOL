      *>--- conformance-case
      *> id: lower_case_changes_only_letters_of_the_locale
      *> rules: [2002-RV-15.45.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.45.3 2): with a locale in effect for character
      *> classification the correspondence "is determined from
      *> locale category LC_CTYPE". The class condition ALPHABETIC-
      *> UPPER takes its letters from the same category of the same
      *> locale (§2002:12.2.5.3 GR7; §2002:8.8.4.1.3.3 GR2). The
      *> function replaces uppercase letters only (1), so a
      *> character it changes is in that class, whatever the locale
      *> holds.
      *> The program takes every character of the alphanumeric set
      *> and counts those the function changes and the class
      *> condition does not name: none.
      *> Fails if the function changes a character that the
      *> locale's class does not hold. A letter left unchanged is
      *> not caught: which letters have a counterpart is the
      *> locale's (4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  HIGHEST PIC 9(9).
       01  I PIC 9(9).
       01  C PIC X.
       01  N-OTHER PIC 9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE HIGHEST = FUNCTION ORD (HIGH-VALUE)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > HIGHEST
               MOVE FUNCTION CHAR (I) TO C
               IF FUNCTION LOWER-CASE (C) NOT = C
                   AND C IS NOT ALPHABETIC-UPPER
                   ADD 1 TO N-OTHER
               END-IF
           END-PERFORM
           IF N-OTHER = 0
               DISPLAY "ONLY LETTERS OF THE LOCALE"
           ELSE
               DISPLAY "WRONG: OTHER CHARACTERS CHANGED"
           END-IF
           STOP RUN.
