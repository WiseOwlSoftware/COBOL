      *>--- conformance-case
      *> id: pb7850-line-after-repeating-group
      *> rules: [SR-13.18.35.3-6, 2002-SR-13.16.33.2-6,
      *>    2014-SR-13.18.35.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR6 a): "If any two or more absolute lines
      *> are defined using line numbers that are not in increasing
      *> numerical order, they shall each be subject to a different
      *> PRESENT WHEN clause."
      *> §2023:13.18.38.4 GR10: an OCCURS clause "causes the entry to
      *> define integer-2 distinct report items".
      *> The group OCCURS 2 TIMES STEP 10 defines lines 3, 5, 13 and
      *> 15; the LINE 8 described after the group is above two of
      *> them. The conforming control is pb7850_line_groups_in_order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY04.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           02  OCCURS 2 TIMES STEP 10.
           03  LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03  LINE 5.
               06  COLUMN 1 PIC X VALUE "A".
           02  LINE 8.
               06  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
