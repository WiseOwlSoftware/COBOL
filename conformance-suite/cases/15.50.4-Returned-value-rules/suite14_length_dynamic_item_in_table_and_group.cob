      *>--- conformance-case
      *> id: suite14_length_dynamic_item_in_table_and_group
      *> rules: [2014-RV-15.46.3-7, RV-15.50.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:15.46.3 RV7: "the current lengths of all subordinate
      *> dynamic-length elementary items"
      *> T-REC holds 4 fixed characters and two elements of 1 fixed
      *> character and a dynamic item each: 4 + (1 + 3) + (1 + 1) = 10,
      *> then 4 + 4 + (1 + 7) = 16. G-REC holds 2 fixed characters and,
      *> in a subordinate group, a dynamic item of 5: 7. A compiler that
      *> counts only the dynamic items directly under the record, or
      *> takes one element's length for both, prints another number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W15KMPJ4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC.
          05 T-F PIC X(4).
          05 T-E OCCURS 2.
             10 T-A PIC X.
             10 T-D PIC X DYNAMIC LENGTH.
       01 G-REC.
          05 G-F PIC X(2).
          05 G-S.
             10 G-D PIC X DYNAMIC LENGTH.
       01 R PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO T-D(1)
           MOVE "z" TO T-D(2)
           MOVE "hello" TO G-D
           MOVE FUNCTION LENGTH(T-REC) TO R
           DISPLAY "TABLE=" R
           MOVE FUNCTION LENGTH(G-REC) TO R
           DISPLAY "GROUP=" R
           MOVE "abcdefg" TO T-D(2)
           MOVE FUNCTION LENGTH(T-REC) TO R
           DISPLAY "GROWN=" R
           STOP RUN.
