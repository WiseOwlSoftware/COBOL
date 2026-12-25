      *>--- conformance-case
      *> id: sort_table_by_element_not_by_occurs_key
      *> rules: [GR-14.9.40.4-23, 2014-GR-14.9.36.3-23,
      *>    2002-GR-14.8.36.3-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR23 (§2014:14.9.36.3 GR23, §2002:14.8.36.3
      *> GR22): "If data-name-1 is omitted, the data item referenced by
      *> data-name-2 is the key data item." The OCCURS clause of E has a
      *> KEY phrase that names K, but the SORT statement has its own KEY
      *> phrase, without a data-name: E itself is the key, so 31, 22, 13
      *> become 13, 22, 31. By K they stand in ascending order already.
      *> Fails if the KEY phrase takes its data-name from the OCCURS
      *> clause: 312213.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTBYEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES ASCENDING KEY IS K.
             10 V PIC 9.
             10 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "312213" TO T
           SORT E ASCENDING
           DISPLAY T
           STOP RUN.
