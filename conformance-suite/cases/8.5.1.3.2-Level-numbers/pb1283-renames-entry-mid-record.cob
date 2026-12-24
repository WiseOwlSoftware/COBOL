      *>--- conformance-case
      *> id: pb1283-renames-entry-mid-record
      *> rules: [GR-8.5.1.3.2-1, SR-13.18.45.3-2, 2014-SR-13.18.45.2-2,
      *>    2002-SR-13.16.43.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the record ends where a later entry follows the RENAMES entry, which the source text shows"}
      *> control: pb1283-renames-entry-mid-record-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR2: "All RENAMES entries referring to data items
      * within a given record shall immediately follow the last data
      * description entry of the associated record description entry."
      * (§2002:13.16.43.2 SR2 and §2014:13.18.45.2 SR2 say the same.)
      * This leg: an entry of the record follows the RENAMES entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
<<     66 X1 RENAMES A. 05 B PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
