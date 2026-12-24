      *>--- conformance-case
      *> id: suite14-class-condition-variable-group
      *> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_class_condition_operand_control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a
      *> data item of class index, object, or pointer or a
      *> variable-length group." §2023:8.8.4.4.3 SR1 has the same
      *> terms. The item of the marked condition is a variable-length
      *> group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9E93419.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  X PIC X(3) VALUE "012".
       01  G.
           02  GX PIC X(3) VALUE "3A5".
       01  V.
           02  VX PIC X(3) VALUE "012".
           02  VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           SET O TO NULL
           MOVE "3" TO VD
           IF X IS NUMERIC DISPLAY "NUMERIC" END-IF
<<         IF V IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
