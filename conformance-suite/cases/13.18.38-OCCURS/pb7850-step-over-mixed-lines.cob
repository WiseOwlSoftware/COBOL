      *>--- conformance-case
      *> id: pb7850-step-over-mixed-lines
      *> rules: [SR-13.18.38.3-26, 2002-SR-13.16.36.2-23,
      *>    2014-SR-13.18.38.2-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR26: "The value of integer-3 shall be
      *> sufficient to prevent the overlapping of any line (in the
      *> case of vertical repetition) or column (in the case of
      *> horizontal repetition) of any two consecutive repetitions of
      *> the associated report item."
      *> One occurrence of the group holds an absolute line 3 and a
      *> relative line two below it, line 5, so a STEP 2 puts line 5
      *> in the second occurrence as well. The conforming control is
      *> pb7850_step_keeps_repetitions_apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY10.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           02  OCCURS 2 TIMES STEP 2.
           03  LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 2.
               06  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
