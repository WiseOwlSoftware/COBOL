      *>--- conformance-case
      *> id: property_clause_absent_in_a_program
      *> rules: [SR-13.18.42.3-1, 2014-SR-13.18.42.2-1,
      *>    2002-SR-13.16.40.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR1: "The PROPERTY clause may be specified
      *> only in the working-storage section of a factory definition or
      *> an instance definition."
      *> The control of 2002-SR-13_16_40_2-1: the same program with the
      *> violation removed (the entry of the program has no PROPERTY
      *> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C118.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
