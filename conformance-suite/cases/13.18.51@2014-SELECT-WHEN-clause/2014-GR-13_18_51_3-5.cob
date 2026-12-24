      *>--- conformance-case
      *> id: 2014-GR-13_18_51_3-5
      *> rules: [2014-GR-13.18.51.3-5, 2014-DOC-A.1-154]
      *> accept: [2014]
      *> requires: [A.3-32, A.3-35, A.4.8, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the clause takes effect here is the
      *> implementor's; where it does, the records with Z select no
      *> record description entry and give I-O status 45, not 00.
      *> §2014:13.18.51.3 GR5 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51NC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d51nc.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-B.
           05  F-B-KEY PIC X.
               88  F-IS-B VALUE "B".
           05  F-B-TXT PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  SRC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "Aone" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "WRITE A " FS
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           DISPLAY "READ " FS
           MOVE "Ztwo" TO SRC
           REWRITE FILE F FROM SRC
           DISPLAY "REWRITE Z " FS
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           MOVE "Btwo" TO SRC
           REWRITE FILE F FROM SRC
           DISPLAY "REWRITE B " FS
           CLOSE F
           OPEN OUTPUT F
           MOVE "Zzzz" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "WRITE Z " FS
           CLOSE F
           STOP RUN.
