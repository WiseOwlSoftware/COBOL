      *>--- conformance-case
      *> id: 2002-RV-15_45_3-4
      *> rules: [2002-RV-15.45.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45.3 4): "If there is no corresponding lowercase
      *> letter for a given uppercase letter, that letter is
      *> unchanged in the returned value". DOUBLE-STRUCK CAPITAL C,
      *> position 8451 of UCS-4, is an uppercase letter with no
      *> lowercase letter in ISO/IEC 10646-1. The function returns it
      *> as it is, alone and between letters that do have a
      *> corresponding letter, which change (rule 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWNONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ UCS-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET UCS-SEQ FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC N(1).
       01 S PIC N(3).
       01 R PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (8451) TO C
           IF FUNCTION LOWER-CASE (C) = C
               DISPLAY "ALONE OK"
           ELSE
               DISPLAY "ALONE WRONG"
           END-IF
           STRING N"A" C N"B" DELIMITED BY SIZE INTO S
           MOVE FUNCTION LOWER-CASE (S) TO R
           IF R (1:1) = N"a" AND R (3:1) = N"b"
               DISPLAY "NEIGHBOURS OK"
           ELSE
               DISPLAY "NEIGHBOURS WRONG"
           END-IF
           IF R (2:1) = C
               DISPLAY "BETWEEN OK"
           ELSE
               DISPLAY "BETWEEN WRONG"
           END-IF
           STOP RUN.
