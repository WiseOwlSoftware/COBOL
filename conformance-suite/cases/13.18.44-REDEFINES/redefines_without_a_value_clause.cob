      *>--- conformance-case
      *> id: redefines_without_a_value_clause
      *> rules: [SR-13.18.44.3-9, 2014-SR-13.18.44.2-9,
      *>    2002-SR-13.16.42.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR9: "Neither this entry nor any entry
      *> subordinate to it shall contain a VALUE clause, unless that
      *> VALUE clause is specified in an entry with the level-number
      *> 88."
      *> The control of pb550-value-in-redefining-entry: the same
      *> program with the violation removed (the redefining entry has
      *> no VALUE clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C048.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(4) VALUE "AAAA".
           05 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" A "|" B "]"
           STOP RUN.
