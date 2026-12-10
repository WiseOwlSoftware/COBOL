      *>--- conformance-case
      *> id: pb6993_assign_using_subscript_out_of_range
      *> rules: [SR-12.4.5.2-7, GR-8.4.2.3.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING subscript is the literal 3 on a
      *> table of 2 occurrences. "The highest permissible occurrence
      *> number for any given dimension of a fixed-capacity or
      *> occurs-depending table is the maximum number of occurrences".
      *>   cite.py: OK  §2023:8.4.2.3.4 GR2
      *> A literal subscript is known at compile time, so the reference
      *> is refused there (docs/conformance, D-CLAUSE-SUBSCRIPT),
      *> COBOL7355.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (3)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
