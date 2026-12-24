      *>--- conformance-case
      *> id: suite14_variable_length_group_moves_control
      *> rules: [2014-GR-8.5.1.9-p2, 2014-SR-14.9.24.2-9,
      *>    SR-8.5.1.12.1-p2, SR-14.9.25.3-9, 2014-SR-14.9.47.2-6,
      *>    SR-14.9.51.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Control of the suite14-variable-length-group tests.
      *> §2014:8.5.1.9 (§2023:8.5.1.12.1) and §2014:14.9.24.2 SR9
      *> (§2023:14.9.25.3 SR9): a variable-length group is moved,
      *> explicitly or by READ INTO and WRITE FROM, only when the other
      *> operand is a compatible group. G2 and G1 are compatible; the
      *> other moves have no variable-length group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WE4EC9EB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14vg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(5).
       WORKING-STORAGE SECTION.
       01  G1.
           02  A1 PIC X(2).
           02  D1 PIC X DYNAMIC LENGTH.
       01  G2.
           02  A2 PIC X(2) VALUE "G2".
           02  D2 PIC X DYNAMIC LENGTH VALUE "HELLO".
       01  X PIC X(5) VALUE "abcde".
       01  Y PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G2 TO G1
           DISPLAY A1 D1
           MOVE "LITER" TO Y
           DISPLAY Y
           MOVE X TO Y
           DISPLAY Y
           OPEN OUTPUT F
           WRITE FR FROM X
           CLOSE F
           OPEN INPUT F
           READ F INTO Y
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY Y
           CLOSE F
           STOP RUN.
