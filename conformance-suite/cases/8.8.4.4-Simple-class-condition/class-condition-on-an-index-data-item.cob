      *>--- conformance-case
      *> id: class-condition-on-an-index-data-item
      *> rules: [SR-8.8.4.4.3-1, 2014-SR-8.8.4.1.3.2-1,
      *>    2002-SR-8.8.4.1.3.2-1, 2002-GR-13.16.58.3-9,
      *>    2014-GR-13.18.60.3-9, GR-13.18.60.4-10]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the item of a
      *>    class condition is not of class index"}
      *> control: class_condition_operand_classes_control
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a
      *> data item of class index, object, or pointer."
      *> §2014:8.8.4.1.3.2 SR1 and §2023:8.8.4.4.3 SR1 name the index
      *> too. IX, a data item of usage index, is of class index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLSI.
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
<<         IF IX IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
