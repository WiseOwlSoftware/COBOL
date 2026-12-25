      *>--- conformance-case
      *> id: redefines-strongly-typed-group-subject
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_absent_beside_a_strongly_typed_group
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> H is a strongly-typed group item and the subject of an entry
      *> with a REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
           05 S1 PIC X(4).
       01 X PIC X(4).
<<     01 H REDEFINES X TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
