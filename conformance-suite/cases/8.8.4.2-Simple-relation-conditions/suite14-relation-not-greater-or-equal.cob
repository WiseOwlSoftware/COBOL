      *>--- conformance-case
      *> id: suite14-relation-not-greater-or-equal
      *> rules: [2002-FMT-8.8.4.1.1.1, 2014-FMT-8.8.4.1.1.1,
      *>    FMT-8.8.4.2.2, 2002-FMT-8.7.5.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_relation_operators_control
      *> source-format: fixed
      *>---
      *> The general relation of §2014:8.8.4.1.1.1 (§2002:8.8.4.1.1.1,
      *> §2023:8.8.4.2.2) prints IS GREATER THAN OR EQUAL TO with no
      *> NOT before the operator. The marked condition has NOT there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W09D271E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A IS NOT GREATER THAN B DISPLAY "NOT GREATER" END-IF
           IF A IS NOT > B DISPLAY "NOT >" END-IF
           IF B IS NOT LESS THAN A DISPLAY "NOT LESS" END-IF
           IF B IS NOT < A DISPLAY "NOT <" END-IF
           IF A IS NOT EQUAL TO B DISPLAY "NOT EQUAL" END-IF
           IF A IS NOT = B DISPLAY "NOT =" END-IF
           IF B IS >= A DISPLAY ">=" END-IF
           IF A IS <= B DISPLAY "<=" END-IF
<<         IF B IS NOT GREATER THAN OR EQUAL TO A STOP RUN END-IF
           IF A IS LESS THAN OR EQUAL TO B DISPLAY "L OR E" END-IF
           STOP RUN.
