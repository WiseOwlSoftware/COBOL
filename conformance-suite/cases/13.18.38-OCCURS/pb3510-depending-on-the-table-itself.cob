      *>--- conformance-case
      *> id: pb3510-depending-on-the-table-itself
      *> rules: [SR-13.18.38.3-2, SR-13.18.38.3-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB3510 - DEPENDING ON names the table's own entry WS-T.
      *> 13.18.38.3 SR2, "Data-name-1 and data-name-2 shall not be
      *> subscripted": WS-T is a table, so a reference to it is subscripted
      *> (COBOL0853, the code this refusal expects - before PB3510 only an
      *> item WITHIN a table drew it, never the table itself); and SR20 - WS-T
      *> occupies the table's own first byte (COBOL0857).
      *> At COBOL-2002 data-name-1 "may be qualified" (13.16.36.2 SR2)
      *> and is subscripted if needed (5.1.3), so WS-T written without
      *> its subscript is refused as a table element reference that
      *> "shall be subscripted" (8.4.1.2.2 SR5), COBOL2270: the 2002
      *> twin is cases/13.16.36@2002-OCCURS-CLAUSE/
      *> pb5658_odo_depending_on_the_table_itself. COBOL0853 is the
      *> refusal at 85, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-H.
               10 WS-T OCCURS 1 TO 5 TIMES DEPENDING ON WS-T PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-T (1)
           DISPLAY WS-G
           STOP RUN.
