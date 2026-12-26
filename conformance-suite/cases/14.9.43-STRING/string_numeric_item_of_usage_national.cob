      *>--- conformance-case
      *> id: string_numeric_item_of_usage_national
      *> rules: [2002-SR-14.8.39.2-1, 2014-SR-14.9.39.2-1,
      *>    SR-14.9.43.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR1 (§2014:14.9.39.2 SR1, §2002:14.8.39.2
      *> SR1): identifiers are of "usage display or national. If any
      *> one of literal-1, literal-2, identifier-1, identifier-2, or
      *> identifier-3 is of class national, then all shall be of
      *> class national."
      *> N9 is of usage national and of class numeric (§2023:8.5.2),
      *> so no operand is of class national and the second sentence
      *> does not apply. A compiler that takes the usage for the
      *> class refuses the statement.
      *> A is moved first and has the first position. The characters
      *> of R that correspond to the national digits of N9 are the
      *> implementor's, so no other position is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNIUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(3) USAGE NATIONAL VALUE 125.
       01 RN PIC X(6) VALUE ALL "*".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "A" N9 "B" DELIMITED BY SIZE INTO RN
           DISPLAY RN (1:1)
           STOP RUN.
