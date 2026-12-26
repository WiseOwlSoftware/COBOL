      *>--- conformance-case
      *> id: class_condition_operand_classes_control
      *> rules: [SR-8.8.4.4.3-1, 2014-SR-8.8.4.1.3.2-1,
      *>    2002-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-6,
      *>    2014-SR-8.8.4.1.3.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.3 SR1: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer, nor a
      *> strongly-typed group, nor a variable-length group."
      *> §2014:8.8.4.1.3.2 SR1 and §2002:8.8.4.1.3.2 SR1 name the index
      *> and the pointer.
      *> The control of the refusals of an index data item, a pointer
      *> and a strongly-typed group in the marked condition: here it
      *> has an elementary alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLSC.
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
           IF X IS NUMERIC DISPLAY "NUMERIC" END-IF
           STOP RUN.
