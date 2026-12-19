      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p4
      *> rules: [2002-GR-9.1.14-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: A shared
      *> physical file shall reside on a device that allows concurrent
      *> access to the file. The implementor shall specify which devices
      *> allow concurrent access to a physical file; what the text
      *> leaves to the implementor, which this test does not show: 'The
      *> implementor shall specify which devices allow concurrent
      *> access' leaves open which devices can hold a shared file; B.3
      *> makes the SHARING clause itself depend on 'the capabilities of
      *> the processor'. No output portably shows the rule (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-24); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRDEV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SHRDEV.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF
           MOVE "SHARED-REC" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           READ SF
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY SF-REC
           END-READ
           CLOSE SF
           STOP RUN.
