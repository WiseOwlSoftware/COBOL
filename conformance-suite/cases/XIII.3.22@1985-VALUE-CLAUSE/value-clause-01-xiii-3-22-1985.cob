      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_22_2
      *> rules: [1985-FMT-XIII.3.22.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.22.2 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE IS WS-TEXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_22_4-1
      *> rules: [1985-GR-XIII.3.22.4-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.22.4 GR1 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1657 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_f07_07
      *> rules: [1985-GR-XIII.3.22.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.22.4 GR2 - "if the elementary report entry
      *> containing the VALUE clause does not contain a GROUP INDICATE
      *> clause, then the printable item will assume the specified
      *> value each time its report group is printed. However, when the
      *> GROUP INDICATE clause is also present, the specified value
      *> will be presented only when certain object time conditions
      *> exist". Detail DL has VALUE "VV" in column 1 (no GROUP
      *> INDICATE) and VALUE "GI" GROUP INDICATE in column 4. RPT has
      *> neither PAGE nor CONTROL, so by §1985:XIII.3.13.4 GR2 the
      *> indicated item is presented the first time DL is presented
      *> after each INITIATE and spaces are supplied thereafter.
      *> DERIVATION. Three GENERATEs, TERMINATE, INITIATE, one more:
      *>   "VV GI 1", "VV    2", "VV    3", "VV GI 4".
      *> Each leg can fail: a missing "VV" on any line breaks the
      *> first sentence; "GI" on line 2 or 3, or missing on line 1
      *> or 4, breaks the second. The report file is read back one
      *> character at a time and each line DISPLAYed.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0707.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85F0707.RPT".
           SELECT IN-FILE ASSIGN TO "G85F0707.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "VV".
           05  COLUMN 4 PIC XX VALUE "GI" GROUP INDICATE.
           05  COLUMN 7 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-N.
           GENERATE DL.
           MOVE 2 TO WS-N.
           GENERATE DL.
           MOVE 3 TO WS-N.
           GENERATE DL.
           TERMINATE RPT.
           INITIATE RPT.
           MOVE 4 TO WS-N.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL WS-EOF = "Y".
           PERFORM SHOW-PARA.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF IN-CH < SPACE
                   PERFORM SHOW-PARA
               ELSE
                   ADD 1 TO WS-LEN
                   MOVE IN-CH TO WS-LINE (WS-LEN:1).
       SHOW-PARA.
           IF WS-LEN > 0
               DISPLAY WS-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-LEN.
       END PROGRAM G85F0707.
      *>--- test
      *> id: 1985-SR-XIII_3_22_3-1
      *> rules: [1985-SR-XIII.3.22.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.22.3 SR1 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1625 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9 VALUE -5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_22_3-2
      *> rules: [1985-SR-XIII.3.22.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.22.3 SR2 (THE VALUE CLAUSE). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1570 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RWVAL85.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS VAL-REPORT.
       REPORT SECTION.
       RD  VAL-REPORT.
       01  DETAIL-LINE TYPE IS DETAIL.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN NUMBER IS 1 PIC ZZ9 VALUE " 12".
               03  COLUMN NUMBER IS 5 PIC ZZ9 VALUE "1234".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE.
           INITIATE VAL-REPORT.
           GENERATE DETAIL-LINE.
           TERMINATE VAL-REPORT.
           CLOSE REPORT-FILE.
           DISPLAY "DONE".
           STOP RUN.
