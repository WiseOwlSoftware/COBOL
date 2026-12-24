      *>--- conformance-case
      *> id: suite14_relation_unequal_control
      *> rules: [2014-FMT-8.8.4.1.1.1, FMT-8.8.4.2.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of suite14-relation-not-unequal. The general relation
      *> of §2014:8.8.4.1.1.1 (§2023:8.8.4.2.2) has the operator <>.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W87D41BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A IS <> B DISPLAY "A AND B" END-IF
           IF A <> 1 DISPLAY "A AND 1" END-IF
           STOP RUN.
