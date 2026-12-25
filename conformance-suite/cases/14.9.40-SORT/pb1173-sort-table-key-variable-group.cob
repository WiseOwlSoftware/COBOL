      *>--- conformance-case
      *> id: pb1173-sort-table-key-variable-group
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb1173-sort-table-key-variable-group-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> kb/Work PB1173 — A TABLE SORT KEY THAT IS A VARIABLE-LENGTH GROUP IS REFUSED BY SR14 d).
      *>   cite.py --check 14.9.40.3 "A key data item shall not reference a variable-length group or an
      *>     occurs-depending group item." -> OK §2023:14.9.40.3 SR14
      *> VG holds only a PIC X DYNAMIC LENGTH item (COBOL-2014), which makes it a variable-length group
      *> (§2023:8.5.1.12.1). The Format-2 sort used to compile this clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 VE OCCURS 3.
             10 VG.
                15 VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
<<         SORT VE ASCENDING KEY VG
           DISPLAY "DONE"
           STOP RUN.
