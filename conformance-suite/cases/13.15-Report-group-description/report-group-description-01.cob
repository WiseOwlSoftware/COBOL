      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c27_report_group_level1_extent
      *> rules: [GR-13.15.4-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.15.4 GR1 — a level 1 entry and its subordinates = a
      *> group
      *> "Each level 1 entry identifies a report group. The report group
      *> is defined by this entry and all its subordinate entries."
      *> cite.py --check 13.15.4 "Each level 1 entry identifies a report
      *>   group. The report group is defined by this entry and all its
      *>   subordinate entries" -> OK §2023:13.15.4 GR1
      *> Supporting rules (each --check OK):
      *>   §2023:13.18.39.4 GR2a "If integer-1 is not specified, the report
      *>     consists of a single page of indefinite length" (RD R-1 has
      *>     no PAGE clause)
      *>   §2023:13.18.35.4 GR5c "If the first LINE NUMBER clause of the
      *>     report group is relative and the report is not divided into
      *>     pages, the report group's first line number is obtained by
      *>     adding integer-2 to the current value of the report's
      *>     LINE-COUNTER" (cite.py labels it 5) 5. c))
      *>   §2023:13.18.35.4 GR7b "If the LINE clause is relative, the new
      *>     line number is determined by adding integer-2 to the
      *>     report's LINE-COUNTER"
      *> The first group is written with level-number 1, the second with
      *> 01: both are level 1 entries. D1 owns ONE line holding A and B;
      *> D2 owns TWO lines, C then D. Each GENERATE prints exactly the
      *> lines of its own group's subordinate entries and nothing of the
      *> other's.
      *>
      *> DERIVATION (LINE-COUNTER starts at 0, every LINE is PLUS 1):
      *>   GENERATE D2 -> line 1 "C", line 2 " D"
      *>   GENERATE D1 -> line 3 "A B"
      *>   GENERATE D2 -> line 4 "C", line 5 " D"
      *> The read-back DISPLAYs each physical line after a "|" (trailing
      *> spaces are not significant): |C, | D, |A B, |C, | D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1C27D.TXT".
           SELECT CHK ASSIGN TO "L1C27D.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1.
       1   D1 TYPE DE.
           3   LINE PLUS 1.
               5   COLUMN 1 PIC X VALUE "A".
               5   COLUMN 3 PIC X VALUE "B".
       01  D2 TYPE DE.
           3   LINE PLUS 1.
               5   COLUMN 1 PIC X VALUE "C".
           3   LINE PLUS 1.
               5   COLUMN 2 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D2.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           DISPLAY "|" WS-LINE.
           MOVE 0 TO WS-I.
           MOVE SPACES TO WS-LINE.
       END PROGRAM L1C27D.
      *>--- test
      *> id: l1c27-report-group-in-working-storage
      *> rules: [SR-13.15.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.15.3 SR1 — a report group entry outside the report
      *> section
      *> "Report group description entries may appear only in the report
      *> section."
      *> cite.py --check 13.15.3 "Report group description entries may
      *>   appear only in the report section" -> OK §2023:13.15.3 SR1
      *> WX is a complete, well-formed report group description entry
      *> (TYPE clause Format 2, §2023:13.18.57.2 "TYPE IS ... DETAIL"; a LINE
      *> entry; a COLUMN/PIC/SOURCE entry beneath it) written in the
      *> WORKING-STORAGE SECTION. In the report section it would be
      *> legal, so its placement is the only reason to reject it. DETAIL
      *> is a reserved word, so at 2002 and later the entry cannot be
      *> read as TYPE clause Format 1 (TYPE TO type-name-1) either.
      *> This is a placement (pure-syntax) rule: the refusal is the
      *> generic parse diagnostic at the first report-group-only word of
      *> the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X VALUE "A".
       01 WX TYPE IS DETAIL.
          03 LINE PLUS 1.
             05 COLUMN 1 PIC X SOURCE WA.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5079-format-2-no-optional-clause
      *> rules: [SR-13.15.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR6: "A format 2 entry must contain at least one optional clause." (cite.py: OK). The
      *> entry `05.` is a bare level-number, which format 2 (1985:XIII.3.9.2) prints with every other part optional.
      *> conformance:pb5079-format-2-no-optional-clause-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079GN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079GN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           05.
               10  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-format-2-no-optional-clause-legal
      *> rules: [SR-13.15.3-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR6: "A format 2 entry must contain at least one optional clause." (cite.py: OK). The
      *> entry `05.` is a bare level-number, which format 2 (1985:XIII.3.9.2) prints with every other part optional.
      *> conformance:pb5079-format-2-no-optional-clause is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079GL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079GL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           05.
               10  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079GL.
      *>--- test
      *> id: pb5079-format-2-without-format-3
      *> rules: [SR-13.15.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR4 c: "At least one format 3 entry must be immediately subordinate to a format 2 entry."
      *> (cite.py: OK). `02  LINE PLUS 1` has a level-number and a LINE NUMBER clause and no PICTURE clause, so it is a format 2 entry
      *> with nothing subordinate. COBOL-2002 and later have one entry format.
      *> conformance:pb5079-format-2-without-format-3-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079FN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           02  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
           02  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-format-2-without-format-3-legal
      *> rules: [SR-13.15.3-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR4 c: "At least one format 3 entry must be immediately subordinate to a format 2 entry."
      *> (cite.py: OK). `02  LINE PLUS 1` has a level-number and a LINE NUMBER clause and no PICTURE clause, so it is a format 2 entry
      *> with nothing subordinate. COBOL-2002 and later have one entry format.
      *> conformance:pb5079-format-2-without-format-3 is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079FL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079FL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           02  LINE PLUS 1 COLUMN 1 PIC X(5) VALUE "HELLO".
           02  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079FL.
      *>--- test
      *> id: pb5079-usage-on-unprinted-format-3
      *> rules: [SR-13.15.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR8 a: "If the USAGE clause appears in a format 3 entry, that entry must define a printable
      *> item." (cite.py: OK). TOT has no COLUMN NUMBER clause, so it defines a sum counter and no printable item (1985:XIII.3.11.4 GR1).
      *> conformance:pb5079-usage-on-unprinted-format-3-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079HN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079HN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  TOT PIC 9(5) SUM WS-AMT USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-usage-on-unprinted-format-3-legal
      *> rules: [SR-13.15.3-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.9.3 SR8 a: "If the USAGE clause appears in a format 3 entry, that entry must define a printable
      *> item." (cite.py: OK). TOT has no COLUMN NUMBER clause, so it defines a sum counter and no printable item (1985:XIII.3.11.4 GR1).
      *> conformance:pb5079-usage-on-unprinted-format-3 is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079HL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079HL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  TOT PIC 9(5) SUM WS-AMT USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079HL.
      *>--- test
      *> id: pb853-report-group-entry-picture
      *> rules: [SR-13.15.3-11]
      *> portable: unverified
      *>---
      *> A GROUP REPORT ENTRY MAY NOT WRITE A PICTURE OR VALUE CLAUSE (kb/Work PB853's §2023:13.15.3 sweep).
      *> ISO/IEC 1989:2023 §2023:13.15.3 SR11: "The PICTURE, COLUMN, SOURCE, VALUE, SUM, and GROUP INDICATE
      *> clauses may be written only in an elementary entry." The 02 below has a subordinate 03, so it is a
      *> group entry; its PICTURE and VALUE were discarded in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB853GEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb853gep.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD RPT.
       01 DET TYPE DE.
          02 LINE 1 PIC X(5) VALUE "GROUP".
             03 COLUMN 1 PIC X(3) SOURCE WS-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
      *>--- test
      *> id: pb1226_report_filler_entry_name
      *> rules: [SR-13.15.3-2, SR-13.18.20.3-2, SR-13.18.20.3-3, GR-13.18.20.4-1, FMT-13.15.2, FMT-13.18.20.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1226/PB1287 - ISO 13.15.2 / 13.18.20: the entry-name clause of a
      *> report group description entry may be written in its FILLER format.
      *> 13.18.20.3 SR3: "If the entry-name clause is specified in a data
      *> description entry or a report group description entry, either
      *> data-name-1 or FILLER shall be specified."
      *>   cite.py: OK  13.18.20.3 3)  (Syntax rules)
      *> 13.18.20.4 GR1: "The word FILLER may be used to name a data, report, or
      *> screen item."
      *>   cite.py: OK  13.18.20.4 1)  (General rule)
      *> 13.18.20.3 SR2: an omitted entry-name clause is FILLER, so a FILLER-named
      *> entry is an unnamed report item exactly like an entry with no name.
      *> The grammar's report arm listed only a cobolWord for the name, so every
      *> entry below was a parse error at every edition.
      *> DERIVATION: PAGE LIMIT 10, HEADING 1, FIRST DETAIL 3.
      *>   PAGE HEADING (an 01 FILLER group): line 1 holds "HDR" at column 1.
      *>   DE D1: line 3 holds the SOURCE item "A" at column 1 and the VALUE
      *>   "XYZ" at column 3, so the line reads "A XYZ".
      *>   Line 2 is unoccupied and prints blank.
      *> The read-back numbers each physical line and prints its first 8 bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226FIL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1226FIL.TXT".
           SELECT CHK ASSIGN TO "PB1226FIL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WA      PIC X     VALUE "A".
       REPORT SECTION.
       RD  R PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 3.
       01  FILLER TYPE PAGE HEADING.
           03  LINE 1.
               05  FILLER COLUMN 1 PIC X(3) VALUE "HDR".
       01  D1 TYPE DE.
           03  LINE 3.
               05  FILLER COLUMN 1 PIC X SOURCE WA.
               05  FILLER COLUMN 3 PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:8) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1226FIL.
      *>--- test
      *> id: pb5316-level-01-format-3-clauses
      *> rules: [SR-13.15.3-3]
      *>---
      *> kb/Work PB5316 - 1985:XIII.3.9.3 SR4a: "The first entry that
      *> describes a report group must be a format 1 entry", and format 1
      *> (1985:XIII.3.9.2) prints the level-number 01, TYPE, LINE, NEXT
      *> GROUP and USAGE only; SR3: "In format 3 the level-number may be
      *> any integer from 02 to 49 inclusive" (cite.py: OK). The 01 entry
      *> below writes PICTURE, SIGN, COLUMN and SOURCE, the clauses of a
      *> format 3 entry, so at COBOL-85 it is refused (COBOL2247).
      *> 2023 has one entry format whose level-number is 1 through 49
      *> (13.15.3 SR3): conformance:pb5316-level-01-format-3-clauses-legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5316A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5316A.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC S99 VALUE -3.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1 COLUMN 1 PIC S99
           SIGN LEADING SEPARATE SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5316-level-01-format-3-clauses-legal
      *> rules: [SR-13.15.3-3]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB5316 - 1985:XIII.3.9.3 SR4a: "The first entry that
      *> describes a report group must be a format 1 entry", and format 1
      *> (1985:XIII.3.9.2) prints the level-number 01, TYPE, LINE, NEXT
      *> GROUP and USAGE only; SR3: "In format 3 the level-number may be
      *> any integer from 02 to 49 inclusive" (cite.py: OK). The 01 entry
      *> below writes PICTURE, SIGN, COLUMN and SOURCE, the clauses of a
      *> format 3 entry, so at COBOL-85 it is refused (COBOL2247).
      *> 2023 has one entry format whose level-number is 1 through 49
      *> (13.15.3 SR3), so it compiles from 2002 (this case); the 85
      *> refusal is conformance:pb5316-level-01-format-3-clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5316B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5316B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC S99 VALUE -3.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1 COLUMN 1 PIC S99
           SIGN LEADING SEPARATE SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5316B.
