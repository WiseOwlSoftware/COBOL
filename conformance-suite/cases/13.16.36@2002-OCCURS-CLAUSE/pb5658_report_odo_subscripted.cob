      *>--- conformance-case
      *> id: pb5658_report_odo_subscripted
      *> rules: [2002-SR-13.16.36.2-2,
      *>     2002-GR-13.16.36.3-7,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *> output-file: {name: P5658R1.TXT,
      *>    expected: pb5658_report_odo_subscripted.exp}
      *>---
      *> kb/Work PB5658 - a report group's OCCURS DEPENDING ON data-
      *> name-1 takes a subscript at COBOL-2002, by the same rule as a
      *> data item's:
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "The value of the data item referenced by data-name-1
      *> represents the current number of occurrences of the subject of
      *> the entry."
      *>   cite.py: OK  §2002:13.16.36.3 GR7
      *> CNT (2) = 3, so the column repeats three times, STEP 2 apart,
      *> at columns 1, 3 and 5. Fails if CNT (1) = 1 is read: one
      *> asterisk. "each successive occurrence is printed at a
      *> horizontal distance integer-3 columns to the right of the
      *> preceding occurrence."
      *>   cite.py: OK  §2002:13.16.36.3 GR12a
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P5658R1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "*"
                OCCURS 1 TO 5 DEPENDING ON CNT (2) STEP 2.
       PROCEDURE DIVISION.
           MOVE 1 TO CNT (1) MOVE 3 TO CNT (2)
           OPEN OUTPUT RPF
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           STOP RUN.
