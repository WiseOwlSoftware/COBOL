      *>--- conformance-case
      *> id: 2014-GR-13_18_13_3-3-2
      *> rules: [2014-GR-13.18.13.3-3, 2014-GR-13.18.13.3-2]
      *> accept: [2014]
      *> requires: [A.1-184-ebcdic, A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.13.3 GR3 (CODE-SET clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "m.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET FOR NATIONAL IS A-NAT.
       01  F-R.
           05  F-T PIC NN.
           05  F-N PIC S9 USAGE NATIONAL
                      SIGN LEADING SEPARATE.
       FD  R.
       01  R-REC PIC N(4).
       WORKING-STORAGE SECTION.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE N"AB" TO F-T.
           MOVE -1 TO F-N.
           WRITE F-R.
           CLOSE F.
           OPEN INPUT R.
           READ R AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "MEDIUM [" R-REC "]".
           CLOSE R.
           STOP RUN.
