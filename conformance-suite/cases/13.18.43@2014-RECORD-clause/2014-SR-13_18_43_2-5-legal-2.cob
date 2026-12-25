      *>--- conformance-case
      *> id: 2014-SR-13_18_43_2-5-legal-2
      *> rules: [2014-SR-13.18.43.2-5, 2002-SR-13.16.41.2-5,
      *>    SR-13.18.43.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.2 SR5 (RECORD clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDEPLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdepls.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           DEPENDING ON W.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       LOCAL-STORAGE SECTION.
       01 W PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE ALL "A" TO F-REC
           MOVE 7 TO W
           WRITE F-REC
           CLOSE F
           MOVE 0 TO W
           OPEN INPUT F
           READ F
           MOVE W TO E
           DISPLAY "LEN=" E
           CLOSE F
           STOP RUN.
