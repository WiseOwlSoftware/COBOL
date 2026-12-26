      *>--- conformance-case
      *> id: redefines-program-pointer-target
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_target_of_class_alphanumeric
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
      *> object, message-tag, or pointer, a strongly-typed group item,
      *> or an item subordinate to a strongly-typed group item."
      *> WS-P, a program-pointer, is of class pointer. Fails if the
      *> compiler looks for USAGE POINTER and not for the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDPPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE PROGRAM-POINTER.
<<     01 WS-A REDEFINES WS-P PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
