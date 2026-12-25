      *>--- conformance-case
      *> id: redefines_subject_of_class_alphanumeric
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> The control of redefines-pointer-subject: the same program
      *> with the violation removed (the redefining item is
      *> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C051.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(16).
       01  P REDEFINES X PIC X(16).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
