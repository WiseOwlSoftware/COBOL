      *>--- conformance-case
      *> id: redefines_target_of_class_alphanumeric
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
      *> object, message-tag, or pointer, a strongly-typed group item,
      *> or an item subordinate to a strongly-typed group item."
      *> The control of pb179-redefines-pointer-target: the same
      *> program with the violation removed (the redefined item is
      *> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C054.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC X(8).
       01 WS-A REDEFINES WS-P PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
