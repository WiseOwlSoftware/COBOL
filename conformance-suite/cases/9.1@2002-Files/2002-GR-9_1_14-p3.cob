      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p3
      *> rules: [2002-GR-9.1.14-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> p3: 'Other facilities may specify some degree of file sharing,
      *> however, their interaction with COBOL file sharing is defined
      *> by the implementor.'; what the text leaves to the implementor,
      *> which this test does not show: 9.1.14 p3: 'their interaction
      *> with COBOL file sharing is defined by the implementor'. How a
      *> job control language or another language interacts with COBOL
      *> file sharing is left open; no COBOL program can show it. The
      *> SHARING clause/phrase is processor-dependent (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHARE1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRTST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "SHARED-REC" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
