      *>--- conformance-case
      *> id: pb5658_odo_subscript_out_of_range
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-8.4.1.2.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the OCCURS DEPENDING ON subscript is the
      *> literal 3 on a table of 2 occurrences; an occurrence number
      *> past the maximum number of occurrences selects no element.
      *>   cite.py: OK  §2002:8.4.1.2.3 GR2
      *> A literal subscript is known when the program is compiled, so
      *> the reference is refused there (D-CLAUSE-SUBSCRIPT), COBOL7355.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (3).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
