      *>--- conformance-case
      *> id: redefines-object-subject
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_subject_not_an_object
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> The REDEFINES clause is specified for a data item of class
      *> object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R009.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(16).
<<     01  O REDEFINES X USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
