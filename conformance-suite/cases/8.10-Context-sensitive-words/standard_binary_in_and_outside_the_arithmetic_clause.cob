      *>--- conformance-case
      *> id: standard_binary_in_and_outside_the_arithmetic_clause
      *> rules: [2014-SR-8.10-T1.64, SR-8.10-T3.17]
      *> accept: {from: 2014}
      *> requires: [A.3-2]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2014:8.10): "If a context-sensitive word is used
      *> where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is
      *> treated as a user-defined word".
      *> STANDARD-BINARY is a keyword in the ARITHMETIC clause and the
      *> name of the data item that receives the sum. 0.5 and 0.25 are
      *> exact in base 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8SBW.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V99 VALUE 0.5.
       01  B PIC 9V99 VALUE 0.25.
       01  STANDARD-BINARY PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE STANDARD-BINARY = A + B
           DISPLAY STANDARD-BINARY
           STOP RUN.
