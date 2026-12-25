      *>--- conformance-case
      *> id: pb1173-sort-table-key-variable-group-control
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb1173-sort-table-key-variable-group: the key data
      *> item is not a variable-length group.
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
                15 VD PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT VE ASCENDING KEY VG
           DISPLAY "DONE"
           STOP RUN.
