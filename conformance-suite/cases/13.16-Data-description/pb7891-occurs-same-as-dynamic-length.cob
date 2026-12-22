      *>--- conformance-case
      *> id: pb7891-occurs-same-as-dynamic-length
      *> rules: [SR-13.16.3-18, 2014-SR-13.16.2-18,
      *>    GR-13.18.49.4-1, 2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.16.3 SR18: with the DYNAMIC LENGTH clause "the only
      *> other clauses permitted are" the level-number, entry-name,
      *> PICTURE, USAGE and VALUE clauses. C takes the clause of A
      *> (§2023:13.18.49.4 GR1) and writes OCCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DYNAMIC LENGTH LIMIT 9.
       01 G.
          05 C OCCURS 3 SAME AS A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
