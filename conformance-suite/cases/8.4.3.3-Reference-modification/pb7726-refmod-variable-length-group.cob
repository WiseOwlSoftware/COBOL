      *>--- conformance-case
      *> id: pb7726-refmod-variable-length-group
      *> rules: [SR-8.4.3.3.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A variable-length group is not reference-modified
      *> (§2014:8.4.2.3.2 SR1, §2023:8.4.3.3.3 SR1; the group is one by
      *> §2014:8.5.1.9, §2023:8.5.1.12). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X DYNAMIC LENGTH LIMIT 4.
       01 T PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G(1:2) TO T.
           STOP RUN.
