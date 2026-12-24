      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_28
      *> rules: [2002-GR-14.5.12.1.5-T14.28]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 28 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 14 row 28: EC-I-O-FILE-SHARING | NF |
      *> I-O status "6x"; the status is set only where the processor
      *> supports file sharing; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 24: "The SHARING clause
      *> in the file control entry and the SHARING phrase on the OPEN
      *> statement are dependent on the capabilities of the processor."
      *> Whether OPEN F2 is refused with status 6x is not fixed (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-24); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-FILE-SHARING.
       SHR-ERR-PARA.
           DISPLAY "SHARING EXCEPTION".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "HELLO" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           DISPLAY "F1 " FS1
           READ F1
           DISPLAY "R1 " R1
           CLOSE F1
           DISPLAY "CONTINUED"
           STOP RUN.
