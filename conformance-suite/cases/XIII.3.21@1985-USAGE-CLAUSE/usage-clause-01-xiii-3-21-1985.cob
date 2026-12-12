      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_21_2
      *> rules: [1985-FMT-XIII.3.21.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.21.2 (THE USAGE CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2198 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUSAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE OMITTED
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-NUM PIC 9(4) VALUE 12.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(4) SOURCE W-NUM USAGE IS COMPUTATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf12_04
      *> rules: [1985-GR-XIII.3.21.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.21.4 GR2 - in the Report Writer module the USAGE
      *> clause "specifies the manner in which a data item is
      *> represented in the storage of a computer. It does not affect
      *> the use of the data item".
      *> The detail group carries USAGE IS DISPLAY at group level
      *> (§1985:XIII.3.21.4 GR1 applies it to each elementary item);
      *> its three printable items are written with USAGE IS DISPLAY,
      *> with USAGE DISPLAY and with no USAGE clause (implicitly
      *> DISPLAY, §1985:XIII.3.21.4 GR4; §1985:XIII.3.21.3 SR3 allows
      *> only DISPLAY). Their SOURCE items hold the same value, -1234,
      *> in BINARY, PACKED-DECIMAL and DISPLAY usage.
      *> DERIVED: neither the report items' written-or-implied usage nor
      *> the SOURCE items' usage affects the use, so each PIC -9999
      *> column prints "-1234": columns 1, 7 and 13 give the line
      *> "-1234 -1234 -1234", read back from the report file.
      *> A column that differs shows a usage changing the item's use.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1204.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "g85bf1204.rpt".
           SELECT IN-FILE ASSIGN TO "g85bf1204.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC  PIC X(17).
       WORKING-STORAGE SECTION.
       01  WB  PIC S9(4) USAGE IS BINARY VALUE -1234.
       01  WP  PIC S9(4) USAGE IS PACKED-DECIMAL VALUE -1234.
       01  WD  PIC S9(4) VALUE -1234.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS 1 USAGE IS DISPLAY.
           05  COLUMN 1  PIC -9999 USAGE IS DISPLAY SOURCE WB.
           05  COLUMN 7  PIC -9999 USAGE DISPLAY SOURCE WP.
           05  COLUMN 13 PIC -9999 SOURCE WD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE AT END MOVE "NO LINE" TO IN-REC.
           DISPLAY "LINE=[" IN-REC "]".
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF1204.
      *>--- test
      *> id: g85_bf13_06
      *> rules: [1985-GR-XIII.3.21.4-3, 1985-GR-XIII.3.21.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.21.4 GR3 - a report item with USAGE IS DISPLAY
      *> (columns 5-7) is in standard data format: its digits are
      *> characters in the printed line.
      *> §1985:XIII.3.21.4 GR4 - a report item with no USAGE on it or
      *> its group (columns 9-11) is implicitly DISPLAY, the same
      *> characters as the explicit one.
      *> Observing the line: §1985:XIII.3.2.4 GR2 leaves the report
      *> file's logical record structure to the implementor. This
      *> compiler's choice is docs/conformance DOC-A.1-159 (every
      *> edition): one print line is one record, its columns written
      *> one byte each with no prefix, the line end after it. The
      *> file is read back one byte per record (DOC-A.1-146 (a): a
      *> fixed-length record sequential file is read in the reading
      *> description's lengths), so the byte count of any file is a
      *> whole number of records and no record length conflict
      *> arises; the first 11 bytes are the 11 columns of line 1.
      *> Expected: NUM=042 042 and SAME.
      *> A leg fails if either item is written in a non-character form
      *> or the two differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1306.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85BF13R".
           SELECT IN-FILE ASSIGN TO "G85BF13R".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-BYTE             PIC X.
       WORKING-STORAGE SECTION.
       01  WS-NUM              PIC 9(3) VALUE 42.
       01  WS-LINE             PIC X(11) VALUE SPACES.
       01  WS-I                PIC 99 VALUE 0.
       01  WS-EOF              PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1  PIC X(4) VALUE "NUM=".
           05  COLUMN 5  PIC 999 SOURCE WS-NUM USAGE IS DISPLAY.
           05  COLUMN 9  PIC 999 SOURCE WS-NUM.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM P-TAKE VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > 11 OR WS-EOF = "Y".
           CLOSE IN-FILE.
           IF WS-EOF = "Y"
               DISPLAY "SHORT FILE".
           DISPLAY WS-LINE.
           IF WS-LINE (5:3) = WS-LINE (9:3)
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT".
           EXIT PROGRAM.
       P-TAKE.
           READ IN-FILE
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               MOVE IN-BYTE TO WS-LINE (WS-I:1).
       END PROGRAM G85BF1306.
      *>--- test
      *> id: 1985-GR-XIII_3_21_4-4
      *> rules: [1985-GR-XIII.3.21.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.21.4 GR4 (THE USAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUSAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWUSAGE".
           SELECT IN-FILE ASSIGN TO "RWUSAGE".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(3) VALUE 42.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS 1.
           05 COLUMN 1 PIC X(4) VALUE "NUM=".
           05 COLUMN 5 PIC 999 SOURCE WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE AT END DISPLAY "NO LINE".
           DISPLAY IN-REC.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       END PROGRAM RWUSAGE.
      *>--- test
      *> id: g85_f10_02
      *> rules: [1985-SR-XIII.3.21.3-1, 1985-SR-XIII.3.21.3-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.21.3 SR1 - "The USAGE clause may be written in any
      *>   data description entry": USAGE on the 01 TYPE DE entry, on a
      *>   LINE group entry and on elementary COLUMN entries.
      *> §1985:XIII.3.21.3 SR2 - D1's group USAGE written again in the
      *>   subordinate group L1 and in the elementary entries at
      *>   COLUMN 5 and COLUMN 2.
      *> DERIVATION. WA = "ABC", WN = 42. Line 1: columns 1-3 "ABC"
      *>   (PIC X(3)), 5-7 "042" (PIC 999), 9-11 " 42" (PIC ZZ9):
      *>   "ABC 042  42". Line 2: column 2-3 "OK": " OK". The program
      *>   reads the report file back and DISPLAYs each nonblank line.
      *> Fails if: the pin refuses a USAGE clause on any of these
      *>   entries, or a printed line differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1002.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F1002.TXT".
           SELECT CHK ASSIGN TO "G85F1002.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WA PIC X(3) VALUE "ABC".
       01  WN PIC 99 VALUE 42.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE USAGE IS DISPLAY.
           03  L1 LINE PLUS 1 USAGE DISPLAY.
               05  COLUMN 1 PIC X(3) SOURCE WA.
               05  COLUMN 5 PIC 999 SOURCE WN USAGE IS DISPLAY.
               05  COLUMN 9 PIC ZZ9 SOURCE WN.
           03  LINE PLUS 1.
               05  COLUMN 2 PIC X(2) VALUE "OK" USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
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
           EXIT PROGRAM.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:12) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85F1002.
      *>--- test
      *> id: 1985-SR-XIII_3_21_3-2
      *> rules: [1985-SR-XIII.3.21.3-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.21.3 SR2 (THE USAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. USGRW.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 REPORT SECTION.
001200 RD  RPT
001300     PAGE LIMIT IS 60 LINES.
001400 01  DL TYPE IS DETAIL USAGE IS DISPLAY.
001450     02 LINE NUMBER IS 1 USAGE IS DISPLAY.
001500       03 COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO"
001600          USAGE IS DISPLAY.
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT RPT-FILE.
002000     INITIATE RPT.
002100     GENERATE DL.
002200     TERMINATE RPT.
002300     CLOSE RPT-FILE.
002400     DISPLAY "USAGE OK".
002500     EXIT PROGRAM.
       END PROGRAM USGRW.
      *>--- test
      *> id: 1985-SR-XIII_3_21_3-3
      *> rules: [1985-SR-XIII.3.21.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.21.3 SR3 (THE USAGE CLAUSE). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2198 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWUSAGE.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO PRINTER.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 WORKING-STORAGE SECTION.
001200 01  WS-N PIC 9(3) VALUE 5.
001300 REPORT SECTION.
001400 RD  RPT
001500     PAGE LIMIT IS 60 LINES.
001600 01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
001700     05  COLUMN 1 PIC 9(3) SOURCE WS-N USAGE COMPUTATIONAL.
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT RPT-FILE.
002200     INITIATE RPT.
002300     GENERATE DTL.
002400     TERMINATE RPT.
002500     CLOSE RPT-FILE.
002600     STOP RUN.
      *>--- test
      *> id: pb5993-report-usage-comp-cites-1985-85
      *> rules: [1985-SR-XIII.3.21.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:XIII.3.21.3 SR3 (cite.py:
      *> OK): "The USAGE clause for a report group item can specify only
      *> USAGE IS DISPLAY." The detail entry writes USAGE COMP, so it
      *> is refused (COBOL2198). The refusal says that only DISPLAY may
      *> be written, never "DISPLAY or NATIONAL" (NATIONAL is COBOL-2002),
      *> and cites the 1985 clause, never §2023:13.18.60.3 SR7. A
      *> compiler that accepts COMP, or a refusal naming NATIONAL or
      *> another edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "p5993r.lst".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3).
       REPORT SECTION.
       RD R1 PAGE LIMIT 60 LINES.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC 9(3) USAGE COMP SOURCE W.
       PROCEDURE DIVISION.
       P-1.
           STOP RUN.
