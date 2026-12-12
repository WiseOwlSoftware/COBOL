      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-linage-qualified-operands
      *> rules: [2002-SR-13.16.32.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.32.2 SR1 - "Data-name-1, data-name-2, data-name-3,
      *> data-name-4 may be qualified and shall reference elementary
      *> unsigned numeric integer data items." All four LINAGE operands
      *> are written qualified (PS/FS/TP/BT OF L1); L2 holds same-named
      *> items with other values, so only qualification picks L1.
      *> L1: page size 3, footing 2, margins 0. L2: 50, 40, 9, 9.
      *> §2002:13.16.32.3 GR7d sets LINAGE-COUNTER to one at OPEN
      *> OUTPUT; GR7c3 adds one per WRITE without ADVANCING; GR7 says
      *> it is the line number within the current page body, so with
      *> the page size 3 of L1 (GR2) it never exceeds 3, and GR7c4 and
      *> §2002:14.8.47.3 GR22a reset it to one when it has reached the
      *> page size: after OPEN it is 1, the first WRITE makes it 2, the
      *> second 3, so over eight WRITEs its largest value is 3 (MAXLC).
      *> With L2's page size 50 it would climb to 9.
      *> §2002:14.8.47.3 GR22b: with the footing start 2 of L1 (GR3)
      *> the second WRITE prints or spaces in the footing area, so an
      *> end-of-page condition occurs and imperative-statement-1 runs
      *> (GR23b): EOP-SEEN=Y. With L2's footing 40, no end-of-page
      *> condition occurs in eight WRITEs.
      *> Only these two facts are pinned; the exact WRITE on which each
      *> end-of-page condition falls is not part of this case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LIN02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFL ASSIGN TO "g2lin01.txt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PFL LINAGE IS PS OF L1 LINES WITH FOOTING AT FS OF L1
               LINES AT TOP TP OF L1 LINES AT BOTTOM BT OF L1.
       01  PR PIC X(10).
       WORKING-STORAGE SECTION.
       01  L1.
           05 PS PIC 99 VALUE 3.
           05 FS PIC 99 VALUE 2.
           05 TP PIC 99 VALUE 0.
           05 BT PIC 99 VALUE 0.
       01  L2.
           05 PS PIC 99 VALUE 50.
           05 FS PIC 99 VALUE 40.
           05 TP PIC 99 VALUE 9.
           05 BT PIC 99 VALUE 9.
       01  MAXLC PIC 99 VALUE 0.
       01  EOP-SEEN PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFL
           PERFORM 8 TIMES
              MOVE "LINE" TO PR
              WRITE PR
                 AT END-OF-PAGE MOVE "Y" TO EOP-SEEN
              END-WRITE
              IF LINAGE-COUNTER > MAXLC
                 MOVE LINAGE-COUNTER TO MAXLC
              END-IF
           END-PERFORM
           CLOSE PFL
           DISPLAY "MAXLC=" MAXLC
           DISPLAY "EOP-SEEN=" EOP-SEEN
           GOBACK.
       END PROGRAM G2LIN02.
      *>--- test
      *> id: pb5658_linage_subscripted_refused
      *> rules: [2002-SR-13.16.32.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on the LINAGE data-names: "shall not be subscripted" and "shall
      *> not be subject to any OCCURS clauses".
      *>   cite.py: OK  §2014:13.18.34.2 SR1
      *>   cite.py: OK  §2023:13.18.34.3 SR1
      *> COBOL-85 admits no subscript on a data-name of a general format
      *> unless the format's rules permit it.
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_linage_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-F ASSIGN TO "P5658L2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD LIN-F LINAGE IS LN (2) LINES.
       01 LIN-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LNT.
          05 LN PIC 99 OCCURS 3.
       PROCEDURE DIVISION.
           OPEN OUTPUT LIN-F CLOSE LIN-F
           STOP RUN.
      *>--- test
      *> id: pb5658_linage_subscripted
      *> rules: [2002-SR-13.16.32.2-1, 2002-GR-13.16.32.3-2, 2002-GR-13.16.32.3-3, 2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> portable: unverified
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
       PROCEDURE DIVISION.
           MOVE 1 TO LN (1) MOVE 5 TO LN (2) MOVE 4 TO LN (3)
           OPEN OUTPUT LIN-F
           WRITE LIN-REC FROM "A" AFTER ADVANCING 2 LINES
             AT END-OF-PAGE DISPLAY "EOP-1"
           END-WRITE
           MOVE LINAGE-COUNTER TO LCV
           DISPLAY "LC=" LCV
           WRITE LIN-REC FROM "B" AFTER ADVANCING 1 LINE
             AT END-OF-PAGE DISPLAY "EOP-2"
           END-WRITE
           MOVE LINAGE-COUNTER TO LCV
           DISPLAY "LC=" LCV
           CLOSE LIN-F
           GOBACK.
       END PROGRAM P5658L1.
      *>--- test
      *> id: pb5658_linage_table_unsubscripted
      *> rules: [2002-SR-13.16.32.2-1, 2002-SR-8.4.1.2.2-5]
      *> portable: unverified
      *>---
      *> LINAGE IS T-LINES names a table element without its
      *> subscript. COBOL-2002 states no OCCURS exclusion for the
      *> LINAGE data-names: they "may be qualified and shall reference
      *> elementary unsigned numeric integer data items".
      *>   cite.py: OK  §2002:13.16.32.2 SR1
      *> A table element reference shall be subscripted, and a LINAGE
      *> operand is none of the listed exceptions, so the refusal is
      *> the subscript count, COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> The 85, 2014 and 2023 refusal of the same program is
      *> cases/13.18.34-LINAGE/pb489-linage-operand-under-occurs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658L3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-F ASSIGN TO "P5658L3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD LIN-F LINAGE IS T-LINES LINES.
       01 LIN-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 T-TAB.
          05 T-LINES PIC 99 OCCURS 3.
       PROCEDURE DIVISION.
           OPEN OUTPUT LIN-F CLOSE LIN-F
           STOP RUN.
