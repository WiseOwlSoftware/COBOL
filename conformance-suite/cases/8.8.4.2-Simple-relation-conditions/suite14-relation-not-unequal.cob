      *>--- conformance-case
      *> id: suite14-relation-not-unequal
      *> rules: [2014-FMT-8.8.4.1.1.1, FMT-8.8.4.2.2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_relation_unequal_control
      *> source-format: fixed
      *>---
      *> The general relation of §2014:8.8.4.1.1.1 (§2023:8.8.4.2.2)
      *> prints IS <> with no NOT before the operator. The marked
      *> condition has NOT there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WB60E332.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF A IS NOT <> B DISPLAY "A AND B" END-IF
           IF A <> 1 DISPLAY "A AND 1" END-IF
           STOP RUN.
