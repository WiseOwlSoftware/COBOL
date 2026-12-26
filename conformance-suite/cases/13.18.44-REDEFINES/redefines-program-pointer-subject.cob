      *>--- conformance-case
      *> id: redefines-program-pointer-subject
      *> rules: [SR-13.18.44.3-12, 2014-SR-13.18.44.2-12,
      *>    2002-SR-13.16.42.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: redefines_subject_of_class_alphanumeric
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR12: "The REDEFINES clause shall not be
      *> specified for a data item of class object, message-tag, or
      *> pointer or a strongly-typed group item."
      *> P, a program-pointer, is of class pointer. Fails if the
      *> compiler looks for USAGE POINTER and not for the class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDPPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(16).
<<     01  P REDEFINES X USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
