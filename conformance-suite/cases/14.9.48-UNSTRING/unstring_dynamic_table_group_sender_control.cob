      *>--- conformance-case
      *> id: unstring_dynamic_table_group_sender_control
      *> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of unstring-dynamic-table-group-sender: identifier-1
      *> is F, whose table has a fixed number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDYNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V.
          05 VT PIC X OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 8.
       01 F.
          05 FT PIC X OCCURS 8 TIMES.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "," TO VT (1)
           MOVE "AB,CD,EF" TO F
           UNSTRING F DELIMITED BY "," INTO A B
           DISPLAY A "|" B
           STOP RUN.
