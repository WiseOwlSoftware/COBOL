      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_35-2
      *> rules: [2002-RV-15.5-T22.35, 2014-RV-15.6-T22.41]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5, table 22, LOCALE-COMPARE: "A character
      *> indicating the result of comparing argument-1 to argument-2
      *> using an ordering defined by a locale". Which of abc and abd
      *> comes first is the locale's; that they differ, that the
      *> comparison with the arguments exchanged gives the opposite
      *> character, and that abc equals itself with trailing spaces
      *> hold in every locale. The result is one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCDRAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(3) VALUE "abc".
       01 A2 PIC X(3) VALUE "abd".
       01 A3 PIC X(6) VALUE "abc   ".
       01 R1 PIC X(2).
       01 R2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-COMPARE (A1 A2) TO R1
           MOVE FUNCTION LOCALE-COMPARE (A2 A1) TO R2
           IF (R1 = "<" AND R2 = ">") OR (R1 = ">" AND R2 = "<")
               DISPLAY "ORDER OK"
           ELSE
               DISPLAY "ORDER WRONG"
           END-IF
           IF FUNCTION LOCALE-COMPARE (A1 A3) = "="
               DISPLAY "EQUAL OK"
           ELSE
               DISPLAY "EQUAL WRONG"
           END-IF
           IF FUNCTION LENGTH (FUNCTION LOCALE-COMPARE (A1 A2)) = 1
               DISPLAY "ONE CHARACTER OK"
           ELSE
               DISPLAY "ONE CHARACTER WRONG"
           END-IF
           STOP RUN.
