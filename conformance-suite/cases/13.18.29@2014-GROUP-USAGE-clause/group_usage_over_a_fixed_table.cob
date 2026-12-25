      *>--- conformance-case
      *> id: group_usage_over_a_fixed_table
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR1: "The GROUP-USAGE clause may be specified
      *> only if the subject of the entry is a group item that is not
      *> strongly typed and not a variable-length group."
      *> The control of 2014-SR-13_18_29_2-1-3: the same program with
      *> the violation removed (the table has a fixed number of
      *> occurrences).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C109.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE NATIONAL.
          05 A PIC N OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           STOP RUN.
