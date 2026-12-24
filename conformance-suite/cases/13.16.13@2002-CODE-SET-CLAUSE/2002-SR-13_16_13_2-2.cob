      *>--- conformance-case
      *> id: 2002-SR-13_16_13_2-2
      *> rules: [2002-SR-13.16.13.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.2 SR2 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3:
      *> with record description entries and no SELECT WHEN, "either
      *> alphabet-name-1 or alphabet-name-2 may be specified, but not
      *> both"; if alphabet-name-2, all items usage national; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT-ALPHA FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NFILE ASSIGN TO "CSNATF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  NFILE
           CODE-SET FOR NATIONAL IS NAT-ALPHA.
       01  NREC.
           05  R-N   PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT NFILE
           MOVE N"XYZ" TO R-N
           WRITE NREC
           CLOSE NFILE
           MOVE SPACES TO R-N
           OPEN INPUT NFILE
           READ NFILE
               AT END DISPLAY "EOF"
           END-READ
           CLOSE NFILE
           IF R-N = N"XYZ"
               DISPLAY "NAT OK"
           ELSE
               DISPLAY "NAT BAD"
           END-IF
           STOP RUN.
