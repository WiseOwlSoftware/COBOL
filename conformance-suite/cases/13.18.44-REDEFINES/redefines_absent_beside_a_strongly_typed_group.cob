      *>--- conformance-case
      *> id: redefines_absent_beside_a_strongly_typed_group
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> The control of redefines-strongly-typed-group-subject: the
      *> same program with the violation removed (the entry has no
      *> REDEFINES clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C191.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
           05 S1 PIC X(4).
       01 X PIC X(4).
       01 H TYPE ST.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
