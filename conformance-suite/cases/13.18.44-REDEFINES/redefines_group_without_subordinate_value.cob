      *>--- conformance-case
      *> id: redefines_group_without_subordinate_value
      *> rules: [SR-13.18.44.3-9, 2014-SR-13.18.44.2-9,
      *>    2002-SR-13.16.42.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR9: "Neither this entry nor any entry
      *> subordinate to it shall contain a VALUE clause, unless that
      *> VALUE clause is specified in an entry with the level-number
      *> 88."
      *> The control of redefines-value-in-subordinate-entry: the same
      *> program with the violation removed (the subordinate entry has
      *> no VALUE clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C049.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  A1 PIC X(2).
           05  A2 REDEFINES A1.
               10  A3 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
