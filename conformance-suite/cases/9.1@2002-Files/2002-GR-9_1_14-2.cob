      *>--- conformance-case
      *> id: 2002-GR-9_1_14-2
      *> rules: [2002-GR-9.1.14-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24]
      *> source-format: fixed
      *>---
      *> §2002:9.1.14 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.14
      *> GR2: open through other connectors in a mode other than input
      *> "will be unsuccessful" while READ ONLY sharing is held; OPEN3
      *> FAILED rests on this; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 24: "The SHARING clause
      *> ... and the SHARING phrase on the OPEN statement are dependent
      *> on the capabilities of the processor." 9.1.14 p4: implementor
      *> specifies which devices allow concurrent access. Whether a
      *> second OPEN is refused is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-24); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-W.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-1.
       DATA DIVISION.
       FILE SECTION.
       FD  FW.
       01  RW PIC X(10).
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST-W PIC XX VALUE SPACES.
       01  ST-1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FW
           MOVE "ALPHA" TO RW
           WRITE RW
           CLOSE FW
           OPEN INPUT SHARING WITH READ ONLY F1
           IF ST-1 (1:1) = "0"
               DISPLAY "OPEN1 OK"
           ELSE
               DISPLAY "OPEN1 FAILED"
           END-IF
           READ F1
               AT END DISPLAY "F1 EOF"
               NOT AT END DISPLAY R1 (1:5)
           END-READ
           CLOSE F1
           STOP RUN.
