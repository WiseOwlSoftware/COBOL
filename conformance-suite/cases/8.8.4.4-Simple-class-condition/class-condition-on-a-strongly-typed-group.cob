      *>--- conformance-case
      *> id: class-condition-on-a-strongly-typed-group
      *> rules: [SR-8.8.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the item of a
      *>    class condition is not a strongly-typed group"}
      *> control: class_condition_operand_classes_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.3 SR1: "Identifier-1 shall not reference a data
      *> item of class index, message-tag, object, or pointer, nor a
      *> strongly-typed group, nor a variable-length group." The type
      *> declaration of S has the STRONG phrase, so S is a
      *> strongly-typed group; an alphanumeric group is legal there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CLSS.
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
<<         IF S IS ALPHABETIC DISPLAY "ALPHABETIC" END-IF
           STOP RUN.
