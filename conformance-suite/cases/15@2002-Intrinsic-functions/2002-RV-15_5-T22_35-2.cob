      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_35-2
      *> rules: [2002-RV-15.5-T22.35, 2014-RV-15.6-T22.41]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.5, table 22, LOCALE-COMPARE: "A character
      *> indicating the result of comparing argument-1 to argument-2
      *> using an ordering defined by a locale". Which of i and I
      *> comes first is the locale's; that they differ is promised of
      *> the locale named. That the comparison with the arguments
      *> exchanged gives the opposite character, and that i equals
      *> itself with trailing spaces, hold in every locale. The
      *> result is one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCDRAFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(1) VALUE "i".
       01 A2 PIC X(1) VALUE "I".
       01 A3 PIC X(6) VALUE "i".
       01 R1 PIC X(2).
       01 R2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-COMPARE (A1 A2 L1) TO R1
           MOVE FUNCTION LOCALE-COMPARE (A2 A1 L1) TO R2
           IF (R1 = "<" AND R2 = ">") OR (R1 = ">" AND R2 = "<")
               DISPLAY "ORDER OK"
           ELSE
               DISPLAY "ORDER WRONG"
           END-IF
           IF FUNCTION LOCALE-COMPARE (A1 A3 L1) = "="
               DISPLAY "EQUAL OK"
           ELSE
               DISPLAY "EQUAL WRONG"
           END-IF
           IF FUNCTION LENGTH
               (FUNCTION LOCALE-COMPARE (A1 A2 L1)) = 1
               DISPLAY "ONE CHARACTER OK"
           ELSE
               DISPLAY "ONE CHARACTER WRONG"
           END-IF
           STOP RUN.
