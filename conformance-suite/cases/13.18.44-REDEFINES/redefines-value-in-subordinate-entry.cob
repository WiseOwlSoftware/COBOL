      *>--- conformance-case
      *> id: redefines-value-in-subordinate-entry
      *> rules: [SR-13.18.44.3-9, 2014-SR-13.18.44.2-9,
      *>    2002-SR-13.16.42.2-10, 1985-SR-VI.5.10.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_group_without_subordinate_value
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR9: "Neither this entry nor any entry
      *> subordinate to it shall contain a VALUE clause, unless that
      *> VALUE clause is specified in an entry with the level-number
      *> 88."
      *> A VALUE clause stands in an entry subordinate to the
      *> redefining entry, not of level-number 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R007.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  A1 PIC X(2).
           05  A2 REDEFINES A1.
<<             10  A3 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
