      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_19_4-2
      *> rules: [1985-GR-XIII.3.19.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR2 (THE SUM CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-VAL PIC 9 VALUE 0.
       01  WS-TOT PIC 99 VALUE 0.
       01  WS-TOT-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 99 SOURCE WS-VAL.
       01  CFF TYPE IS CONTROL FOOTING FINAL
           LINE NUMBER IS PLUS 1.
           05  TOT COLUMN 1 PIC 99 SUM WS-VAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SHOW-SUM SECTION.
           USE BEFORE REPORTING CFF.
       SHOW-SUM-PARA.
           MOVE TOT TO WS-TOT.
           MOVE WS-TOT TO WS-TOT-E
           DISPLAY WS-TOT-E.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-VAL.
           GENERATE DL.
           MOVE 2 TO WS-VAL.
           GENERATE DL.
           MOVE 3 TO WS-VAL.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM SUMTST.
      *>--- test
      *> id: g85_bf09_09
      *> rules: [1985-GR-XIII.3.19.4-3, 1985-GR-XIII.3.19.4-8, 1985-GR-XIII.3.19.4-10, 1985-GR-XIII.3.19.4-12]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR3 - one sum counter per entry however many
      *> SUM clauses it has (S3: two SUM clauses, each with its own
      *> UPON).
      *> §1985:XIII.3.19.4 GR8 - UPON subtotals only on the named
      *> details (S8 UPON D1; S3's clauses).
      *> §1985:XIII.3.19.4 GR10 - an addend named twice is added twice,
      *> and a detail named twice in UPON increments twice (S10: 4 x
      *> WS-A per D1).
      *> §1985:XIII.3.19.4 GR12 - INITIATE sets the counters to zero;
      *> without RESET a counter is reset when its own control footing
      *> is processed (S3 S8 S10 S11B); RESET ON FINAL resets it at the
      *> FINAL level (S11).
      *>   cite.py: OK  §1985:XIII.3.19.4 GR3 "Only one sum counter
      *>     exists for an elementary report entry"
      *>   cite.py: OK  §1985:XIII.3.19.4 GR8 "The UPON phrase provides
      *>     the capability to accomplish selective subtotalling"
      *>   cite.py: OK  §1985:XIII.3.19.4 GR10 "the incrementing occurs
      *>     repeatedly, as many times as data-name appears in the UPON
      *>     phrase"
      *>   cite.py: OK  §1985:XIII.3.19.4 GR12 "Sum counters are
      *>     initially set to zero by the report writer control system
      *>     during the execution of the INITIATE statement"
      *>   (§1985:XIII.4.4.4 GR1 "All sum counters are set to zero" and
      *>     §1985:XIII.3.20.4 GR10 a-f state the same times.)
      *>   cite.py: OK  §1985:XIII.3.19.4 GR7 "Subtotalling is
      *>     accomplished only during execution of GENERATE statements
      *>     and after any control break processing"
      *> DERIVATION. Every counter is set to 500 before INITIATE;
      *> INITIATE zeroes them (GR12), so no 5nn appears. GENERATEs (key,
      *> detail, A, B): (1,D1,1) (1,D2,2,10) (1,D1,3) (2,D2,4,20)
      *> (2,D1,5). Key group 1: S3 = 1 + 10 + 3 = 14 (A on D1, B on D2,
      *> one counter: GR3); S8 = 1 + 3 = 4 (GR8); S10 = 4 x (1 + 3) = 16
      *> (GR10); S11 = S11B = 1 + 2 + 3 = 6. The 4th GENERATE breaks:
      *> CF-K's USE (§1985:XIII.3.20.4 GR10c shows 014 004 016 006
      *> 006, then S3 S8 S10 S11B reset and S11 does not (GR12). Its
      *> subtotalling follows the break (GR7): S3 = 20, S11 = 10, S11B =
      *> 4; the 5th adds A 5 on D1: S3 25, S8 5, S10 20, S11 15, S11B 9.
      *> TERMINATE processes CF-K (025 005 020 015 009) and then CF-F,
      *> whose USE shows SF = 15 and S11 = 15 (still not reset); the
      *> FINAL level then resets S11 and SF, and CF-K's level reset
      *> S11B: END 000 000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0909.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf0909.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9     VALUE 1.
       01  WS-A    PIC 9     VALUE 0.
       01  WS-B    PIC 99    VALUE 0.
       01  WS-O1   PIC 999.
       01  WS-O2   PIC 999.
       01  WS-O3   PIC 999.
       01  WS-O4   PIC 999.
       01  WS-O5   PIC 999.
       01  WS-O1-E PIC ZZ9.
       01  WS-O2-E PIC ZZ9.
       01  WS-O3-E PIC ZZ9.
       01  WS-O4-E PIC ZZ9.
       01  WS-O5-E PIC ZZ9.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-KEY.
       01  D1 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
       01  D2 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC 99 SOURCE WS-B.
       01  CF-K TYPE CF WS-KEY LINE PLUS 1.
           05  S3 COLUMN 1 PIC 999 SUM WS-A UPON D1 SUM WS-B UPON D2.
           05  S8 COLUMN 5 PIC 999 SUM WS-A UPON D1.
           05  S10 COLUMN 9 PIC 999 SUM WS-A WS-A UPON D1 D1.
           05  S11 COLUMN 13 PIC 999 SUM WS-A RESET ON FINAL.
           05  S11B COLUMN 17 PIC 999 SUM WS-A.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           05  SF COLUMN 1 PIC 999 SUM WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFK-SEC SECTION.
           USE BEFORE REPORTING CF-K.
       CFK-PARA.
           MOVE S3 TO WS-O1.
           MOVE S8 TO WS-O2.
           MOVE S10 TO WS-O3.
           MOVE S11 TO WS-O4.
           MOVE S11B TO WS-O5.
           MOVE WS-O1 TO WS-O1-E
           MOVE WS-O2 TO WS-O2-E
           MOVE WS-O3 TO WS-O3-E
           MOVE WS-O4 TO WS-O4-E
           MOVE WS-O5 TO WS-O5-E
           DISPLAY "CF-K " WS-O1-E " " WS-O2-E " " WS-O3-E " " WS-O4-E
               " "
               WS-O5-E.
       CFF-SEC SECTION.
           USE BEFORE REPORTING CF-F.
       CFF-PARA.
           MOVE SF TO WS-O1.
           MOVE S11 TO WS-O4.
           MOVE WS-O1 TO WS-O1-E
           MOVE WS-O4 TO WS-O4-E
           DISPLAY "CF-F " WS-O1-E " " WS-O4-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           MOVE 500 TO S3 S8 S10 S11 S11B SF.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 1 TO WS-KEY MOVE 1 TO WS-A GENERATE D1.
           MOVE 1 TO WS-KEY MOVE 2 TO WS-A MOVE 10 TO WS-B GENERATE D2.
           MOVE 1 TO WS-KEY MOVE 3 TO WS-A GENERATE D1.
           MOVE 2 TO WS-KEY MOVE 4 TO WS-A MOVE 20 TO WS-B GENERATE D2.
           MOVE 2 TO WS-KEY MOVE 5 TO WS-A GENERATE D1.
           TERMINATE R-1.
           CLOSE PRT.
           MOVE S11 TO WS-O4.
           MOVE S11B TO WS-O5.
           MOVE WS-O4 TO WS-O4-E
           MOVE WS-O5 TO WS-O5-E
           DISPLAY "END " WS-O4-E " " WS-O5-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0909.
      *>--- test
      *> id: 1985-GR-XIII_3_19_4-4
      *> rules: [1985-GR-XIII.3.19.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR4 (THE SUM CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMMOVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTFILE.
           SELECT IN-FILE ASSIGN TO RPTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 999.
       01  W-EOF PIC X VALUE "N".
       01  W-LINE PIC X(20) VALUE SPACES.
       01  W-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 1.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC ZZ9.99 SOURCE W-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC ZZ9.99 SUM W-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 12 TO W-AMT.
           GENERATE DET-LINE.
           MOVE 30 TO W-AMT.
           GENERATE DET-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL W-EOF = "Y".
           PERFORM SHOW-PARA.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO W-EOF.
           IF W-EOF = "N"
               IF IN-CH < SPACE
                   PERFORM SHOW-PARA
               ELSE
                   ADD 1 TO W-LEN
                   MOVE IN-CH TO W-LINE (W-LEN:1).
       SHOW-PARA.
           IF W-LEN > 0
               DISPLAY W-LINE
               MOVE SPACES TO W-LINE
               MOVE 0 TO W-LEN.
       END PROGRAM SUMMOVE.
