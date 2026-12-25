      *>--- conformance-case
      *> id: unstring-dynamic-table-group-sender
      *> rules: [SR-14.9.48.3-10, 2014-SR-14.9.44.2-10]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: unstring_dynamic_table_group_sender_control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.3 SR10 (§2014:14.9.44.2 SR10): "Identifier-1,
      *> identifier-2, identifier-3, identifier-4 or identifier-5, shall
      *> not reference a variable-length group." V is one because a
      *> dynamic-capacity table is subordinate to it. A compiler that
      *> looks for a dynamic-length elementary item alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDYNG.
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
<<         UNSTRING V DELIMITED BY "," INTO A B
           DISPLAY A "|" B
           STOP RUN.
