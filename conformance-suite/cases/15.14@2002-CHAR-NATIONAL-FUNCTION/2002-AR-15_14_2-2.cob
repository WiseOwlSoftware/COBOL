      *>--- conformance-case
      *> id: 2002-AR-15_14_2-2
      *> rules: [2002-AR-15.14.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.14.2 2): "The value of argument-1 shall be greater
      *> than zero and less than or equal to the number of positions
      *> in the national program collating sequence." The smallest
      *> value allowed, 1, and the next ones give the characters the
      *> alphabet of literals puts there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" ALSO N"B" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION CHAR-NATIONAL (I) = N"C"
               DISPLAY "ONE OK"
           ELSE
               DISPLAY "ONE WRONG"
           END-IF
           ADD 2 TO I
           IF FUNCTION CHAR-NATIONAL (I) = N"D"
               DISPLAY "THREE OK"
           ELSE
               DISPLAY "THREE WRONG"
           END-IF
           STOP RUN.
