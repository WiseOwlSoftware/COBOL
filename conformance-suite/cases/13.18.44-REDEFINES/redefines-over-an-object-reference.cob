      *>--- conformance-case
      *> id: redefines-over-an-object-reference
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_absent_beside_an_object_reference
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
      *> object, message-tag, or pointer, a strongly-typed group item,
      *> or an item subordinate to a strongly-typed group item."
      *> Data-name-2, O, is of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N003.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
<<     01 H REDEFINES O PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
