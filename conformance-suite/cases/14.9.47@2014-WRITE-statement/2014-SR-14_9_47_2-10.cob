      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-10
      *> rules: [2014-SR-14.9.47.2-10]
      *> accept: [2014]
      *> requires: [2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.2 SR10 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFNAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d066sq.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC N(4).
       WORKING-STORAGE SECTION.
       01  NW PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F
           WRITE FILE F FROM FUNCTION NATIONAL-OF(NW)
           CLOSE F
           OPEN INPUT F
           MOVE N"    " TO R
           READ F
           IF R = N"abcd" DISPLAY "NAT OK" ELSE DISPLAY "NAT BAD"
           END-IF
           CLOSE F
           STOP RUN.
