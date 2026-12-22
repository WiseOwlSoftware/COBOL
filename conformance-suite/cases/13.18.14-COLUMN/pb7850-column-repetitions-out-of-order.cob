      *>--- conformance-case
      *> id: pb7850-column-repetitions-out-of-order
      *> rules: [SR-13.18.14.3-7, 2002-SR-13.16.14.2-7,
      *>    2014-SR-13.18.14.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.14.3 SR7: "Within a given report line, any two
      *> or more absolute items defined using column numbers that are
      *> not in increasing numerical order shall be subject to a
      *> different PRESENT WHEN clause."
      *> §2023:13.18.38.4 GR10: an OCCURS clause "causes the entry to
      *> define integer-2 distinct report items".
      *> The four items stand in columns 1, 10, 3 and 12 in the order
      *> they are defined: none overlaps another, and the third is
      *> out of order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY13.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE LINE 3.
           05  OCCURS 2 TIMES STEP 2.
               07  COLUMN 1 10 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
