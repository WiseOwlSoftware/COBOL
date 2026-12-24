      *>--- conformance-case
      *> id: pb5658_linage_subscripted
      *> rules: [2002-SR-13.16.32.2-1, 2002-GR-13.16.32.3-2,
      *>    2002-GR-13.16.32.3-3, 2002-SR-8.4.1.2.2-5,
      *>    2002-FMT-13.3.4.1]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> kb/Work PB5658 - at COBOL-2002 the LINAGE clause's data-names
      *> take a subscript: "Data-name-1, data-name-2, data-name-3, data-
      *> name-4 may be qualified and shall reference elementary unsigned
      *> numeric integer data items."
      *>   cite.py: OK  §2002:13.16.32.2 SR1
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> The page size is "the value of the data item referenced by
      *> data-name-1" and the footing start "the value of the data item
      *> referenced by data-name-2".
      *>   cite.py: OK  §2002:13.16.32.3 GR2
      *>   cite.py: OK  §2002:13.16.32.3 GR3
      *> LN (2) = 5 is the page size and LN (3) = 4 the footing start.
      *> The first WRITE spaces 2 lines from line 1: LINAGE-COUNTER is
      *> 3, short of the footing. The second reaches line 4, inside the
      *> footing area, an end-of-page condition: "This occurs when the
      *> associated LINAGE-COUNTER is equal to or exceeds the current
      *> value of the footing start and is less than the page size."
      *>   cite.py: OK  §2002:14.8.47.3 GR22b
      *> Fails if another element is read: LN (1) = 1 as page size or
      *> footing start ends the page at the first WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658L1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-F ASSIGN TO "P5658L1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD LIN-F LINAGE IS LN (2) LINES WITH FOOTING AT LN (3)
               LINES AT TOP LN (1) LINES AT BOTTOM LN (1).
       01 LIN-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LNT.
          05 LN PIC 99 OCCURS 3.
       01 LCV PIC 9.
       01  LCV-E PIC X.
       PROCEDURE DIVISION.
           MOVE 1 TO LN (1) MOVE 5 TO LN (2) MOVE 4 TO LN (3)
           OPEN OUTPUT LIN-F
           WRITE LIN-REC FROM "A" AFTER ADVANCING 2 LINES
             AT END-OF-PAGE DISPLAY "EOP-1"
           END-WRITE
           MOVE LINAGE-COUNTER TO LCV
           MOVE LCV TO LCV-E
           DISPLAY "LC=" LCV-E
           WRITE LIN-REC FROM "B" AFTER ADVANCING 1 LINE
             AT END-OF-PAGE DISPLAY "EOP-2"
           END-WRITE
           MOVE LINAGE-COUNTER TO LCV
           MOVE LCV TO LCV-E
           DISPLAY "LC=" LCV-E
           CLOSE LIN-F
           STOP RUN.
