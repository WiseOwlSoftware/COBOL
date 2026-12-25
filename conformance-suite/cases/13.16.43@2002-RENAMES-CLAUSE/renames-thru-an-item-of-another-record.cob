      *>--- conformance-case
      *> id: renames-thru-an-item-of-another-record
      *> rules: [SR-13.18.45.3-4, 2014-SR-13.18.45.2-4,
      *>    2002-SR-13.16.43.2-4, 1985-SR-VI.5.11.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: renames-thru-an-item-of-another-record-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR4: "Data-name-2 and data-name-3 shall be
      *> names of elementary items or groups of elementary items in
      *> the same record". B1 is an item of the record B that the
      *> entry follows, and A1, data-name-3, is an item of the record
      *> A.
      *> Fails if the compiler asks this of data-name-2 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  A1 PIC X(2).
       01  B.
           05  B1 PIC X(2).
           05  B2 PIC X(2).
<<     66  X1 RENAMES B1 THRU A1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
