      *>--- conformance-case
      *> id: pb7850-line-inside-one-occurrence
      *> rules: [SR-13.18.35.3-6, 2002-SR-13.16.33.2-6,
      *>    2014-SR-13.18.35.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR6 b): "If any two or more lines, or
      *> groups of lines, overlap each other, they shall each be
      *> subject to a different PRESENT WHEN clause."
      *> §2023:13.18.38.4 GR10: an OCCURS clause "causes the entry to
      *> define integer-2 distinct report items".
      *> Inside one occurrence of the group, LINE 3 OCCURS 3 TIMES
      *> STEP 2 defines lines 3, 5 and 7, and the LINE 5 after it is
      *> one of them. The conforming control is
      *> pb7850_line_groups_in_order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY05.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           02  OCCURS 2 TIMES STEP 10.
           03  LINE 3 OCCURS 3 TIMES STEP 2.
               06  COLUMN 1 PIC X VALUE "A".
           03  LINE 5.
               06  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
