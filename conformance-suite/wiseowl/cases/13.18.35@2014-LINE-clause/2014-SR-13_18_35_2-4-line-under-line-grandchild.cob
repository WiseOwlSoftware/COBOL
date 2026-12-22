      *>--- conformance-case
      *> id: 2014-SR-13_18_35_2-4-line-under-line-grandchild
      *> rules: [2014-SR-13.18.35.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.35.2 SR4: a refusal. The rule forbids one
      *> construct of the program below; WiseOwl refuses it at 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHAPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  N PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           03  LINE 3.
               05  G1.
                   07  LINE PLUS 1.
                       09  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
