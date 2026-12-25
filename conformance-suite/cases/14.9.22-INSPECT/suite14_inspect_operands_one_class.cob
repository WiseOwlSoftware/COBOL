      *>--- conformance-case
      *> id: suite14_inspect_operands_one_class
      *> rules: [SR-14.9.22.3-2, 2014-SR-14.9.21.2-2,
      *>    2002-SR-14.8.21.2-2, SR-14.9.22.3-4, 2014-SR-14.9.21.2-4,
      *>    2002-SR-14.8.21.2-4, 2002-SR-14.8.21.2-1, SR-14.9.22.3-1,
      *>    GR-14.9.22.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.2 SR2: "Identifier-3, ... , identifier-n shall
      *> reference an elementary item described implicitly or
      *> explicitly as usage display or national." SR4: if any operand
      *> "references an elementary data item or literal of class
      *> boolean or national, then all shall reference a data item or
      *> literal of class boolean or national, respectively."
      *> The legal side, three times: every operand of class national
      *> (N1 with NA and NB), every operand of class boolean and usage
      *> display (B1 with BT), and every operand alphanumeric (D1 with
      *> DA, DB1, DX, DF and DT), where DA has usage display by its
      *> picture and DB1 by its clause. No national or boolean item is
      *> displayed or changed; the counts are shown.
      *> Each TALLYING phrase names two counters. A character is
      *> counted for the first operand that matches it (§2014:14.9.21.3
      *> GR8), so T2 counts the characters in its range that are not
      *> counted in T1.
      *> National: ABCABC holds two A, and after the first B there are
      *> C, A, B and C, of which A is counted in T1: 2 and 3. Boolean:
      *> 1010 holds two 1, and after the first 1 there are 0, 1 and 0:
      *> 2 and 2. Alphanumeric: the counts of the national item; then A
      *> becomes X after the first B, and BC becomes YZ everywhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14INSCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N(6) USAGE NATIONAL VALUE N"ABCABC".
       01  NA PIC N USAGE NATIONAL VALUE N"A".
       01  NB PIC N USAGE NATIONAL VALUE N"B".
       01  B1 PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01  BT PIC 1 USAGE DISPLAY VALUE B"1".
       01  D1 PIC X(6) VALUE "ABCABC".
       01  DA PIC X VALUE "A".
       01  DB1 PIC X USAGE DISPLAY VALUE "B".
       01  DX PIC X VALUE "X".
       01  DF PIC X(2) VALUE "BC".
       01  DT PIC X(2) VALUE "YZ".
       01  T1 PIC 9 VALUE 0.
       01  T2 PIC 9 VALUE 0.
       01  E1 PIC Z9.
       01  E2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT N1 TALLYING T1 FOR ALL NA
               T2 FOR CHARACTERS AFTER INITIAL NB
           PERFORM SHOW-P
           INSPECT B1 TALLYING T1 FOR ALL BT
               T2 FOR CHARACTERS AFTER INITIAL BT
           PERFORM SHOW-P
           INSPECT D1 TALLYING T1 FOR ALL DA
               T2 FOR CHARACTERS AFTER INITIAL DB1
           PERFORM SHOW-P
           INSPECT D1 REPLACING ALL DA BY DX AFTER INITIAL DB1
           DISPLAY D1
           INSPECT D1 CONVERTING DF TO DT
           DISPLAY D1
           STOP RUN.
       SHOW-P.
           MOVE T1 TO E1
           MOVE T2 TO E2
           DISPLAY "COUNTS" E1 E2
           MOVE 0 TO T1 T2.
