      *>--- conformance-case
      *> id: 2002-RV-15_78_3-4
      *> rules: [2002-RV-15.78.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.78.3 4): "If there is no corresponding uppercase
      *> letter for a given lowercase letter, that letter is
      *> unchanged in the returned value". LATIN SMALL LETTER KRA,
      *> position 313 of UCS-4, is a lowercase letter with no
      *> uppercase letter in ISO/IEC 10646-1. The function returns it
      *> as it is, alone and between letters that do have a
      *> corresponding letter, which change (rule 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPNONE.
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
           MOVE FUNCTION CHAR-NATIONAL (313) TO C
           IF FUNCTION UPPER-CASE (C) = C
               DISPLAY "ALONE OK"
           ELSE
               DISPLAY "ALONE WRONG"
           END-IF
           STRING N"a" C N"b" DELIMITED BY SIZE INTO S
           MOVE FUNCTION UPPER-CASE (S) TO R
           IF R (1:1) = N"A" AND R (3:1) = N"B"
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
