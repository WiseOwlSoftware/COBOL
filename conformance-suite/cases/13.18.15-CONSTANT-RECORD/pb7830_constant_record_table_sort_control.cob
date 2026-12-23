      *>--- conformance-case
      *> id: pb7830_constant_record_table_sort_control
      *> rules: [SR-13.18.15.3-2, 2014-SR-13.18.15.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.15.3 SR2 (§2014:13.18.15.2): neither the subject
      *> of a CONSTANT RECORD clause nor an item subordinate to it
      *> "shall be specified as a receiving data item". SORT presents
      *> the sorted table in the table it names, so the table is a
      *> receiving operand. This program names an ordinary item in that
      *> place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7830M21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CT PIC X OCCURS 3 VALUES "C" "B" "A" FROM (1).
       01 OG.
          05 OT PIC X OCCURS 3 VALUES "C" "B" "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT OT ON ASCENDING KEY OT
           DISPLAY OG
           STOP RUN.
