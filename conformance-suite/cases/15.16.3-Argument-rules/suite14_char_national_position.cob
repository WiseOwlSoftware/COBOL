      *>--- conformance-case
      *> id: suite14_char_national_position
      *> rules: [AR-15.16.3-2, 2014-AR-15.15.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Argument-1 of FUNCTION CHAR-NATIONAL is a position in the
      *> national program collating sequence, from 1 (§2014:15.15.2 AR2,
      *> §2023:15.16.3 AR2). The alphabet gives the positions 1, 2 and 3
      *> to C, A and B. The number of positions is the implementor's, so
      *> no position above 3 is used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CHNP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET NAT-SEQ FOR NATIONAL IS N"C" N"A" N"B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (1) TO N.
           IF N = N"C" DISPLAY "1 C" ELSE DISPLAY "1 WRONG" END-IF.
           MOVE FUNCTION CHAR-NATIONAL (2) TO N.
           IF N = N"A" DISPLAY "2 A" ELSE DISPLAY "2 WRONG" END-IF.
           MOVE FUNCTION CHAR-NATIONAL (3) TO N.
           IF N = N"B" DISPLAY "3 B" ELSE DISPLAY "3 WRONG" END-IF.
           STOP RUN.
