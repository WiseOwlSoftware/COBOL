      *>--- conformance-case
      *> id: group_usage_on_a_weakly_typed_group
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
      *>    2002-SR-13.16.27.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR1: "The GROUP-USAGE clause may be specified
      *> only if the subject of the entry is a group item that is not
      *> strongly typed and not a variable-length group."
      *> The control of 2014-SR-13_18_29_2-1: the same program with the
      *> violation removed (the type declaration is weak).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C081.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF GROUP-USAGE NATIONAL.
          05 A PIC N(2).
       01 G TYPE T.
       PROCEDURE DIVISION.
           STOP RUN.
