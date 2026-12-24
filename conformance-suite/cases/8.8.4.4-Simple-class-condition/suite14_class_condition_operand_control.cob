      *>--- conformance-case
      *> id: suite14_class_condition_operand_control
      *> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Control of suite14-class-condition-object and
      *> suite14-class-condition-variable-group. §2014:8.8.4.1.3.2 SR1
      *> (§2023:8.8.4.4.3 SR1): the item of a class condition is not of
      *> class object and is not a variable-length group. A
      *> fixed-length group and an elementary item are legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W7EE5D34.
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
           IF G IS NOT NUMERIC DISPLAY "NOT NUMERIC" END-IF
           STOP RUN.
