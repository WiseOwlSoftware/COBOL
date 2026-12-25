      *>--- conformance-case
      *> id: redefines-strongly-typed-target
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_weakly_typed_target
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
      *> object, message-tag, or pointer, a strongly-typed group item,
      *> or an item subordinate to a strongly-typed group item."
      *> Data-name-2 is a strongly-typed group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05  S1 PIC XX.
           05  S2 PIC XX.
       01  G TYPE ST.
<<     01  H REDEFINES G PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
