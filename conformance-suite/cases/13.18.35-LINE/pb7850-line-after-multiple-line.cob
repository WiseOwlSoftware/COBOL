      *>--- conformance-case
      *> id: pb7850-line-after-multiple-line
      *> rules: [SR-13.18.35.3-6, 2002-SR-13.16.33.2-6,
      *>    2014-SR-13.18.35.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR6 a): "If any two or more absolute lines
      *> are defined using line numbers that are not in increasing
      *> numerical order, they shall each be subject to a different
      *> PRESENT WHEN clause."
      *> §2023:13.18.35.4 GR9: "A multiple LINE clause is
      *> functionally equivalent to a LINE clause with a single
      *> operand, together with a simple OCCURS clause".
      *> LINE 3 7 defines lines 3 and 7; the LINE 5 described after
      *> them is not below line 7. Comparing the first line of each
      *> entry alone would let it pass. The conforming control is
      *> pb7850_line_groups_in_order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY03.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           03  LINE 3 7.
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
