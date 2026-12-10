      *>--- conformance-case
      *> id: pb6993_record_depending_subscript_out_of_range
      *> rules: [SR-13.18.43.3-6, GR-8.4.2.3.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON subscript is
      *> the literal 3 on a table of 2 occurrences. "The highest
      *> permissible occurrence number for any given dimension of a
      *> fixed-capacity or occurs-depending table is the maximum number
      *> of occurrences".
      *>   cite.py: OK  §2023:8.4.2.3.4 GR2
      *> A literal subscript is known at compile time, so the reference
      *> is refused there (docs/conformance, D-CLAUSE-SUBSCRIPT),
      *> COBOL7355; compiled, the length register would lie past the
      *> table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (3).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
