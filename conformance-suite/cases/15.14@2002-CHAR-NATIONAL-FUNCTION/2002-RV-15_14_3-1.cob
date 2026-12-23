      *>--- conformance-case
      *> id: 2002-RV-15_14_3-1
      *> rules: [2002-FMT-15.14.1, 2002-RV-15.14.3-1,
      *>    2002-RV-15.14.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.1: FUNCTION CHAR-NATIONAL ( argument-1 ).
      *> §2002:15.14.3 1): "The returned value is the character in
      *> the national program collating sequence having the ordinal
      *> position specified by argument-1." The alphabet of literals
      *> fixes the positions: C is 1, A and B are both 2, D is 3. 2):
      *> "If more than one character has the same position in the
      *> national program collating sequence, the character returned
      *> is the first character defined for that character position":
      *> A, which the ALPHABET clause gives before B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNATPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" ALSO N"B" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION CHAR-NATIONAL (1) = N"C"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST WRONG"
           END-IF
           IF FUNCTION CHAR-NATIONAL (2) = N"A" AND FUNCTION
                  CHAR-NATIONAL (2) NOT = N"C"
               DISPLAY "SHARED OK"
           ELSE
               DISPLAY "SHARED WRONG"
           END-IF
           IF FUNCTION CHAR-NATIONAL (K) = N"D"
               DISPLAY "THIRD OK"
           ELSE
               DISPLAY "THIRD WRONG"
           END-IF
           IF FUNCTION LENGTH (FUNCTION CHAR-NATIONAL (K)) = 1
               DISPLAY "LENGTH OK"
           ELSE
               DISPLAY "LENGTH WRONG"
           END-IF
           STOP RUN.
