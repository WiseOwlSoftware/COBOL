      *>--- conformance-case
      *> id: pb7850_line_groups_in_order
      *> rules: [SR-13.18.35.3-6, 2002-SR-13.16.33.2-6,
      *>    2014-SR-13.18.35.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.35.3 SR6 a): "If any two or more absolute lines
      *> are defined using line numbers that are not in increasing
      *> numerical order, they shall each be subject to a different
      *> PRESENT WHEN clause."
      *> §2023:13.18.35.3 SR6 b): "If any two or more lines, or
      *> groups of lines, overlap each other, they shall each be
      *> subject to a different PRESENT WHEN clause."
      *> §2023:13.18.35.3 SR6 e): "If the description of any absolute
      *> line appears later than that of a relative line, they shall
      *> each be subject to a different PRESENT WHEN clause."
      *> §2023:13.18.38.4 GR10: an OCCURS clause "causes the entry to
      *> define integer-2 distinct report items".
      *> §2023:13.18.35.4 GR9: "A multiple LINE clause is
      *> functionally equivalent to a LINE clause with a single
      *> operand, together with a simple OCCURS clause".
      *> Nineteen details whose lines the rules permit; each leg
      *> displays LINE-COUNTER after its GENERATE, the number of the
      *> last line printed (§2023:13.18.35.4 GR1). A leg that is
      *> refused, or placed otherwise, fails.
      *> D1 3 5 7, 8. D2 3 5 7, 8. D3 3 5, 6 9. D4 3 5, 6 8. D5 3 5,
      *> 6. D6 3 5, 5 (LINE PLUS 0 overwrites, GR3). D7 3 5 7, 8. D8
      *> 3 5 13 15 (the lines of two entries alternate and are in
      *> order). D9 3 5 7 13 15 17. D10 the same by OCCURS. D11 3 4 7
      *> 8: the absolute line is described before the relative one.
      *> D12 3 5 13 15, 16.
      *> D13 to D17 and D19 hold lines out of order, equal, or
      *> absolute after relative, each under a PRESENT WHEN clause
      *> the other lacks; W1 = 1 is true and W2 = 1 false: D13 3 7.
      *> D14 5. D15 8. D16 4. D17 5. D19 3 13. D18 3 5, 6 8 10 (N =
      *> 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY20.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  N PIC 9 VALUE 3.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES.
       01  D1 TYPE DE.
           03 LINE 3 5 7.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 8.
               06  COLUMN 1 PIC X VALUE "A".
       01  D2 TYPE DE.
           03 LINE 3 OCCURS 3 TIMES STEP 2.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 8.
               06  COLUMN 1 PIC X VALUE "A".
       01  D3 TYPE DE.
           03 LINE 3 5.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 6 9.
               06  COLUMN 1 PIC X VALUE "A".
       01  D4 TYPE DE.
           03 LINE 3 5.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE PLUS 1 PLUS 2.
               06  COLUMN 1 PIC X VALUE "A".
       01  D5 TYPE DE.
           03 LINE 3 PLUS 2.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE PLUS 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D6 TYPE DE.
           03 LINE 3 5.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE PLUS 0.
               06  COLUMN 1 PIC X VALUE "A".
       01  D7 TYPE DE.
           03 LINE 3 OCCURS 3 TIMES STEP 2.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE PLUS 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D8 TYPE DE.
           02 OCCURS 2 TIMES STEP 10.
           03 LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5.
               06  COLUMN 1 PIC X VALUE "A".
       01  D9 TYPE DE.
           02 OCCURS 2 TIMES STEP 10.
           03 LINE 3 5.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 7.
               06  COLUMN 1 PIC X VALUE "A".
       01  D10 TYPE DE.
           02 OCCURS 2 TIMES STEP 10.
           03 LINE 3 OCCURS 2 TIMES STEP 2.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 7.
               06  COLUMN 1 PIC X VALUE "A".
       01  D11 TYPE DE.
           02 OCCURS 2 TIMES STEP 4.
           03 LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE PLUS 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D12 TYPE DE.
           02 OCCURS 2 TIMES STEP 10.
           03 LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5.
               06  COLUMN 1 PIC X VALUE "A".
           02 LINE 16.
               05  COLUMN 1 PIC X VALUE "A".
       01  D13 TYPE DE.
           03 LINE 3 7 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D14 TYPE DE.
           03 LINE 3 OCCURS 3 TIMES STEP 2 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D15 TYPE DE.
           02 OCCURS 2 TIMES STEP 10 PRESENT WHEN W2 = 1.
           03 LINE 3.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5.
               06  COLUMN 1 PIC X VALUE "A".
           02 LINE 8 PRESENT WHEN W1 = 1.
               05  COLUMN 1 PIC X VALUE "A".
       01  D16 TYPE DE.
           03 LINE 3 PLUS 2 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 4 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D17 TYPE DE.
           02 PRESENT WHEN W1 = 1.
           03 LINE 3 7 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 5 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "A".
       01  D18 TYPE DE.
           03 LINE 3 5.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 6 OCCURS 1 TO 3 TIMES DEPENDING ON N STEP 2.
               06  COLUMN 1 PIC X VALUE "A".
       01  D19 TYPE DE.
           02 OCCURS 2 TIMES STEP 10.
           03 LINE 3 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "A".
           03 LINE 3 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D1 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D2
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D2 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D3
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D3 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D4
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D4 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D5
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D5 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D6
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D6 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D7
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D7 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D8
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D8 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D9
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D9 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D10
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D10 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D11
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D11 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D12
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D12 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D13
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D13 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D14
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D14 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D15
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D15 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D16
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D16 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D17
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D17 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D18
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D18 " LC-E
           TERMINATE R1
           INITIATE R1
           GENERATE D19
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "D19 " LC-E
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
