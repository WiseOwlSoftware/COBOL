      *>--- conformance-case
      *> id: class-condition-on-a-pointer
      *> rules: [SR-8.8.4.4.3-1, 2014-SR-8.8.4.1.3.2-1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the item of a
      *>    class condition is not of class pointer"}
      *> control: class_condition_operand_classes_control
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a
      *> data item of class index, object, or pointer or a
      *> variable-length group." §2023:8.8.4.4.3 SR1 names the pointer
      *> too. P is of class pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           02  TX PIC X(3).
       01  S TYPE T.
       01  IX USAGE INDEX.
       01  P USAGE POINTER.
       01  X PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO TX OF S
           SET P TO NULL
<<         IF P IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
