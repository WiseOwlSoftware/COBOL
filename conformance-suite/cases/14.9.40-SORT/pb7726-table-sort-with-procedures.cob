      *>--- conformance-case
      *> id: pb7726-table-sort-with-procedures
      *> rules: [FMT-14.9.40.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The table SORT format has no INPUT or OUTPUT PROCEDURE phrase
      *> (§2002:14.8.36.1, §2014:14.9.36.1, §2023:14.9.40.2). (kb/Work
      *> PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS 3 TIMES PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT T ON ASCENDING KEY T
               INPUT PROCEDURE IS P1 OUTPUT PROCEDURE IS P1.
           STOP RUN.
       P1.
           CONTINUE.
