      *>--- conformance-case
      *> id: 2014-GR-13_18_13_3-4
      *> rules: [2014-GR-13.18.13.3-4]
      *> accept: [2014]
      *> requires: [2014-A.3-21, 2014-A.3-26, 2014-A.3-29, 2014-A.4.7, 2014-A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.13.3 GR4 (CODE-SET clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18a by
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
       FD  F CODE-SET IS A-EBC.
       01  REC-A SELECT WHEN IS-A.
           05  A-KEY PIC X.
               88  IS-A VALUE "A".
           05  A-TXT PIC X(4).
       01  REC-B SELECT WHEN OTHER.
           05  B-KEY PIC X.
           05  B-BIN PIC 9(8) COMP.
       FD  R.
       01  R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WA PIC X(5) VALUE "ACD23".
       01  WB PIC X(5) VALUE "BCD23".
       01  I PIC 9.
       01  O PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           WRITE FILE F FROM WB.
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ [" REC-A "]".
           REWRITE FILE F FROM WA.
           CLOSE F.
           PERFORM SHOW.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "READ [" REC-A "]".
           REWRITE FILE F FROM WB.
           CLOSE F.
           PERFORM SHOW.
           STOP RUN.
       SHOW.
           OPEN INPUT R.
           READ R AT END DISPLAY "NO RECORD" END-READ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE FUNCTION ORD(R-REC(I:1)) TO O
               DISPLAY "M " O
           END-PERFORM.
           CLOSE R.
