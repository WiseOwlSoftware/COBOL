      *>--- conformance-case
      *> id: pb5658_odo_depending_on_the_table_itself
      *> rules: [2002-SR-13.16.36.2-2, 2002-SR-8.4.1.2.2-5,
      *>     2002-SR-13.16.36.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> DEPENDING ON names the table's own entry WS-T, unsubscripted.
      *> At COBOL-2002 data-name-1 "may be qualified" and is a
      *> user-defined word "including qualification and subscription
      *> if needed".
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *>   cite.py: OK  §2002:5.1.3
      *> WS-T is a table element, and a DEPENDING ON operand is none of
      *> the exceptions to "Each table element reference shall be
      *> subscripted", so the refusal is the subscript count, COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> Subscripted or not, WS-T also lies inside the table's own
      *> bytes, which SR18 forbids; the binder reports the first.
      *>   cite.py: OK  §2002:13.16.36.2 SR18
      *> The 85, 2014 and 2023 refusal of the same program is
      *> cases/13.18.38-OCCURS/pb3510-depending-on-the-table-itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O5.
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
