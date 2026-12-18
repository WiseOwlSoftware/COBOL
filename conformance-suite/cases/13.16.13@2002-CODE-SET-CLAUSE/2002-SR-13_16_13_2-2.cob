      *>--- conformance-case
      *> id: 2002-SR-13_16_13_2-2
      *> rules: [2002-SR-13.16.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.13.2 SR2 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AN-ALPHA FOR ALPHANUMERIC IS NATIVE
           ALPHABET NAT-ALPHA FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NFILE ASSIGN TO "CSNATF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  NFILE
           CODE-SET ALPHANUMERIC IS AN-ALPHA
                    NATIONAL IS NAT-ALPHA.
       01  NREC.
           05  R-AN  PIC X(3).
           05  R-N   PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT NFILE
           MOVE "ABC" TO R-AN
           MOVE N"XYZ" TO R-N
           WRITE NREC
           CLOSE NFILE
           MOVE SPACES TO R-AN
           MOVE SPACES TO R-N
           OPEN INPUT NFILE
           READ NFILE
               AT END DISPLAY "EOF"
           END-READ
           CLOSE NFILE
           DISPLAY R-AN
           IF R-N = N"XYZ"
               DISPLAY "NAT OK"
           ELSE
               DISPLAY "NAT BAD"
           END-IF
           STOP RUN.
