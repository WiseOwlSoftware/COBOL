      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p7
      *> rules: [2002-GR-9.1.14-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p7 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> p7: Multiple paths of access may exist in the same runtime
      *> element. Two file connectors open at once on one physical file
      *> depend on sharing support; what the text leaves to the
      *> implementor, which this test does not show: B.3 24: the SHARING
      *> phrase on the OPEN statement is dependent on the capabilities
      *> of the processor. 9.1.14 p4: implementor specifies which
      *> devices allow concurrent access. Whether the 2nd OPEN succeeds
      *> is open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-24); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTIPATH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SHAREDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-A.
           SELECT FILE-B ASSIGN TO "SHAREDAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A PIC X(5).
       FD  FILE-B.
       01  REC-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT-A PIC XX VALUE SPACES.
       01  WS-STAT-B PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A
           MOVE "ALPHA" TO REC-A
           WRITE REC-A
           MOVE "BRAVO" TO REC-A
           WRITE REC-A
           CLOSE FILE-A
           OPEN INPUT FILE-B
           READ FILE-B
           DISPLAY "B1 " REC-B
           READ FILE-B
           DISPLAY "B2 " REC-B
           CLOSE FILE-B
           OPEN INPUT FILE-A
           READ FILE-A
           DISPLAY "A1 " REC-A
           CLOSE FILE-A
           STOP RUN.
