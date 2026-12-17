      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-19
      *> rules: [2002-GR-14.8.26.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR19 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OPMF1.DAT"
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "OPMF2.DAT"
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           DISPLAY S1 " " S2
           MOVE "AAAAA" TO R1
           WRITE R1
           MOVE "BBBBB" TO R2
           WRITE R2
           CLOSE F1 F2
           OPEN INPUT F1 F2
           DISPLAY S1 " " S2
           READ F1
           READ F2
           DISPLAY R1 " " R2
           CLOSE F1 F2
           STOP RUN.
