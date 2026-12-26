      *>--- conformance-case
      *> id: class-condition-of-an-object-reference
      *> rules: [SR-8.8.4.4.3-1, 2014-SR-8.8.4.1.3.2-1,
      *>    2002-SR-8.8.4.1.3.2-1, GR-13.18.60.4-22]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "the item of a
      *>    class condition is not of class object"}
      *> control: class_condition_operand_classes_control
      *>---
      *> §2023:8.8.4.4.3 SR1: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer". The 2014
      *> (8.8.4.1.3.2 SR1) and 2002 texts name the class object too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLSO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           02  TX PIC X(3).
       01  S TYPE T.
       01  IX USAGE INDEX.
       01  P USAGE POINTER.
       01  O USAGE OBJECT REFERENCE.
       01  X PIC X(3) VALUE "012".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO TX OF S
           SET P TO NULL
<<         IF O IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
