      *>--- conformance-case
      *> id: suite14_dynamic_table_value_capacity
      *> rules: [GR-14.6.2.3.2-L2.6, 2014-GR-14.6.2.1.2.1-L2.5]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:14.6.2.1.2.1 GRL2.5: "except where the table is defined
      *> by an elementary entry with a VALUE clause, the capacity of the
      *> table is set to the minimum capacity specified in the
      *> corresponding OCCURS clause"
      *> A and B are tables defined by an elementary entry with a VALUE
      *> clause, so the minimum capacity does not give their initial
      *> capacity: TO (3) gives A the capacity 3, and B, with no TO
      *> phrase, takes the expected capacity 4. C has no VALUE clause
      *> and takes its minimum, 2. The second call finds the last-used
      *> capacities 5, 2 and 3, and CANCEL restores the initial ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1CF8BNV.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W1CF8BNVN" AS NESTED
           CALL "W1CF8BNVN" AS NESTED
           CANCEL "W1CF8BNVN"
           CALL "W1CF8BNVN" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1CF8BNVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
          05 A PIC 9 OCCURS DYNAMIC CAPACITY IN CA
             FROM 1 TO 5 VALUES ARE 7 FROM (1) TO (3).
       01 GB.
          05 B PIC 9 OCCURS DYNAMIC CAPACITY IN CB
             FROM 1 TO 4 VALUES ARE 8 FROM (1).
       01 GC.
          05 C PIC 9 OCCURS DYNAMIC CAPACITY IN CC
             FROM 2 TO 4.
       01 NN.
          05 N PIC 9/ OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CA TO N(1)
           MOVE CB TO N(2)
           MOVE CC TO N(3)
           DISPLAY NN
           MOVE A(3) TO N(1)
           MOVE B(2) TO N(2)
           MOVE 0 TO N(3)
           DISPLAY NN
           SET CA TO 5
           SET CB TO 2
           SET CC TO 3
           GOBACK.
       END PROGRAM W1CF8BNVN.
       END PROGRAM W1CF8BNV.
