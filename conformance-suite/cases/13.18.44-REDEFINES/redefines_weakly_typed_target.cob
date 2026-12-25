      *>--- conformance-case
      *> id: redefines_weakly_typed_target
      *> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
      *>    2002-SR-13.16.42.2-14, SR-13.18.57.3-4,
      *>    2014-SR-13.18.57.2-4, 2002-SR-13.16.55.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
      *> object, message-tag, or pointer, a strongly-typed group item,
      *> or an item subordinate to a strongly-typed group item."
      *> The control of redefines-strongly-typed-target: the same
      *> program with the violation removed (the redefined group is
      *> weakly typed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C055.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF.
           05  S1 PIC XX.
           05  S2 PIC XX.
       01  G TYPE ST.
       01  H REDEFINES G PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
