      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_10_7-p4
      *> rules: [1985-GR-XIII.3.10.7-p3, 1985-GR-XIII.3.10.7-p4, 1985-GR-XIII.3.10.9-p3, 1985-GR-XIII.3.10.9-p4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.7 p4; §1985:XIII.3.10.7 p5; §1985:XIII.3.10.9
      *> p4; §1985:XIII.3.10.9 p5 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *  g3-blank-row: §1985:XIII.3.10.7 and XIII.3.10.9, Tables 2 and
      *  4 footnotes ** and ***: a page heading and a page footing with
      *  NO LINE NUMBER and NO NEXT GROUP clause take the blank/blank
      *  row: only rules 3c/4b (PH) and 3b/5d (PF) apply, no limit or
      *  next group rule. Expected: neither group is presented, and
      *  LINE-COUNTER is unaffected: 00 before DE, 05 before RF.
      *  PAGE LIMIT 30 HEADING 1 FD 3 LD 15 FOOTING 20; DE LINE 5;
      *  RF LINE PLUS 2 with no page footing presented -> 2 + 20 = 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G3BLANK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g3blank.txt".
           SELECT CHK ASSIGN TO "g3blank.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-T.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-ZERO PIC 9     VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-OK   PIC 9     VALUE 0.
       01  WS-LC-E PIC Z9.
       01  WS-OK-E PIC X.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-T PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 15 FOOTING 20.
       01  PH-T TYPE PH.
           02  PH-T-S PIC 9 SOURCE WS-ZERO.
       01  DE-T TYPE DE LINE 5.
           02  COLUMN 1 PIC X(3) VALUE "DET".
       01  PF-T TYPE PF.
           02  PF-T-S PIC 9 SOURCE WS-ZERO.
       01  RF-T TYPE RF LINE PLUS 2.
           02  COLUMN 1 PIC X(3) VALUE "RFT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DD SECTION.
           USE BEFORE REPORTING DE-T.
       DD-1.
           MOVE LINE-COUNTER OF R-T TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE LINE-COUNTER " WS-LC-E.
           IF WS-LC = 0 ADD 1 TO WS-OK.
       DT SECTION.
           USE BEFORE REPORTING RF-T.
       DT-1.
           MOVE LINE-COUNTER OF R-T TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE RF LINE-COUNTER " WS-LC-E.
           IF WS-LC = 5 ADD 1 TO WS-OK.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT PRT.
           INITIATE R-T.
           GENERATE DE-T.
           TERMINATE R-T.
           CLOSE PRT.
           PERFORM READ-BACK.
           IF WS-OK = 4
               DISPLAY "BLANK-ROW OK"
           ELSE
               MOVE WS-OK TO WS-OK-E
               DISPLAY "BLANK-ROW FAIL " WS-OK-E
           END-IF.
           EXIT PROGRAM.
       READ-BACK.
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
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-FF
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   ADD 1 TO WS-PG
                   MOVE 0 TO WS-LN
               ELSE
                   IF CHK-REC NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "PAGE " WS-PG-E " LINE " WS-LN-E " ["
                   WS-LINE(1:4)
                   "]"
               IF WS-LN = 5 AND WS-LINE(1:3) = "DET" ADD 1 TO WS-OK
               END-IF
               IF WS-LN = 22 AND WS-LINE(1:3) = "RFT" ADD 1 TO WS-OK
               END-IF
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G3BLANK.
      *>--- test
      *> id: 1985-GR-XIII_3_10_8-1
      *> rules: [1985-GR-XIII.3.10.8-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.8 GR1 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUPPER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwupper.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9  VALUE 0.
       01  WS-PC   PIC 9.
       01  WS-LC   PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-N-E PIC X.
       01  WS-PC-E PIC X.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMIT IS 10 LINES HEADING 2
           FIRST DETAIL 6 LAST DETAIL 8.
       01  CH-F TYPE IS CONTROL HEADING FINAL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(6) VALUE "DETAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "INITIATE   LINE " WS-LC-E.
           PERFORM GEN-P 4 TIMES.
           TERMINATE R1.
           CLOSE RPT.
           EXIT PROGRAM.
       GEN-P.
           ADD 1 TO WS-N.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-N TO WS-N-E
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "GENERATE " WS-N-E " PAGE " WS-PC-E " LINE " WS-LC-E.
       END PROGRAM RWUPPER.
      *>--- test
      *> id: 1985-GR-XIII_3_10_8-2
      *> rules: [1985-GR-XIII.3.10.8-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.8 GR2 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWLOW".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-PAGE PIC 9.
       01  WS-LINE PIC 99.
       01  WS-PAGE-E PIC X.
       01  WS-LINE-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL
           PAGE LIMIT IS 10 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 3
           FOOTING 5.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "ITEM".
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           GENERATE DET.
           PERFORM SHOW-POSITION.
           GENERATE DET.
           PERFORM SHOW-POSITION.
           GENERATE DET.
           PERFORM SHOW-POSITION.
           TERMINATE RPT.
           PERFORM SHOW-POSITION.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       SHOW-POSITION.
           MOVE PAGE-COUNTER TO WS-PAGE.
           MOVE LINE-COUNTER TO WS-LINE.
           MOVE WS-PAGE TO WS-PAGE-E
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "PAGE " WS-PAGE-E " LINE " WS-LINE-E.
       END PROGRAM RWLOW.
      *>--- test
      *> id: 1985-GR-XIII_3_10_8-3
      *> rules: [1985-GR-XIII.3.10.8-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.8 GR3 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FITTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PRINTER".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-PC PIC 9.
       01  W-PC-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 3 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           GENERATE DET.
           GENERATE DET.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-PC TO W-PC-E
           DISPLAY W-PC-E.
           GENERATE DET.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-PC TO W-PC-E
           DISPLAY W-PC-E.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM FITTEST.
      *>--- test
      *> id: pb6778_next_page_detail_after_suppressed_85
      *> rules: [1985-GR-XIII.3.10.8-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6778 (the body-group sibling of its report-footing
      *> rule) - an NP detail after the first detail was SUPPRESSed.
      *> §1985:XIII.3.10.8 GR3c (cite.py: OK): the RWCS advances only
      *> "If a body group has been presented on the page to which the
      *> report is currently positioned"; otherwise, with no saved next
      *> group integer, "If saved next group integer was not so set, the
      *> body group shall be presented on the page to which the report is
      *> currently positioned". §1985:XIII.4.6.4 GR3 (cite.py: OK): a
      *> SUPPRESS inhibits "The presentation of the print lines of the
      *> report group", so the suppressed D1 presents nothing.
      *> DERIVATION. PAGE LIMIT 12, HEADING 1, FIRST DETAIL 3, LAST
      *> DETAIL 10, FOOTING 11. GENERATE D1: its USE BEFORE REPORTING
      *> procedure SUPPRESSes it, page 1 stays empty, LINE-COUNTER 0.
      *> GENERATE D2 (LINE 4 ON NEXT PAGE): no body group is on page 1
      *> and no saved integer is set, so D2 is presented on page 1, line
      *> 4. TERMINATE presents nothing else. PAGE-COUNTER 1,
      *> LINE-COUNTER 4. The leg fails if the suppressed group counts as
      *> a presented body group (PAGE-COUNTER 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6778SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB6778SD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RN.
       WORKING-STORAGE SECTION.
       01  WS-PC   PIC Z9.
       01  WS-LC   PIC Z9.
       REPORT SECTION.
       RD  RN PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 10 FOOTING 11.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "D1".
       01  D2 TYPE DETAIL LINE 4 ON NEXT PAGE.
           02  COLUMN 1 PIC XX VALUE "D2".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP SECTION.
           USE BEFORE REPORTING D1.
       SUP-P.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RN.
           GENERATE D1.
           GENERATE D2.
           TERMINATE RN.
           MOVE PAGE-COUNTER OF RN TO WS-PC.
           MOVE LINE-COUNTER OF RN TO WS-LC.
           DISPLAY "PC " WS-PC " LC " WS-LC.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB6778SD.
      *>--- test
      *> id: 1985-GR-XIII_3_10_8-4
      *> rules: [1985-GR-XIII.3.10.8-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.8 GR4 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFIRST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 18.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           INITIATE R1.
           GENERATE DL.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E.
           GENERATE DL.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC=" WS-LC-E.
           TERMINATE R1.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM RWFIRST.
      *>--- test
      *> id: pb5853_unpaged_first_line_zero_85
      *> rules: [1985-GR-XIII.3.10.8-4, 1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> output-file: {name: pb5853a.txt, expected: pb5853_unpaged_first_line_zero_85.exp}
      *>---
      *> A report with no PAGE clause whose first body group begins
      *> LINE PLUS 0 presents its first line on line 0 (kb/Work
      *> PB5853). The rules, each cite.py --check OK:
      *> §1985:XIII.3.5.6 GR4 - INITIATE sets LINE-COUNTER to zero.
      *> §1985:XIII.3.15.3 SR1 - "Integer-2 may be zero".
      *> §1985:XIII.3.10.8 GR4d (PAGE clause omitted) - "The sum of
      *> the content of LINE-COUNTER and the integer of the first
      *> LINE NUMBER clause defines the line number on which the
      *> first print line is presented".
      *> §1985:XIII.3.10.8 GR6d - "The final LINE-COUNTER setting is
      *> the line number on which the final print line of the body
      *> group was presented".
      *> Derivation: GENERATE D1 - A on 0 + 0 = 0, B on 0 + 2 = 2,
      *> LINE-COUNTER 2. GENERATE D2 - C on 2 + 1 = 3, LINE-COUNTER
      *> 3. Why it can fail: an engine that will not present line 0
      *> moves A to line 1 and prints 003 and 004.
      *> The file: line 0 is where the device rests before its first
      *> line, the same physical line as line 1 (the empty-page rest
      *> position of docs/conformance/4/ADVANCING-ZERO.md); the later
      *> lines keep the relative spacing (§1985:XIII.3.10.8 GR4d):
      *> A, one blank line, B, C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5853A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5853a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-LC PIC 9(3).
       01  W-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL.
           05  LINE PLUS 0.
               10  COLUMN 1 PIC X VALUE "A".
           05  LINE PLUS 2.
               10  COLUMN 1 PIC X VALUE "B".
       01  D2 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           MOVE LINE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC0 " W-LC-E.
           GENERATE D1.
           MOVE LINE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC1 " W-LC-E.
           GENERATE D2.
           MOVE LINE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC2 " W-LC-E.
           TERMINATE R1.
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM PB5853A.
      *>--- test
      *> id: g85_bf36_02
      *> rules: [1985-GR-XIII.3.10.8-4, 1985-GR-XIII.3.10.8-6, 1985-GR-XIII.3.10.8-p1]
      *> accept: [85]
      *>---
      *  §1985:XIII.3.10.8 GR4 - body group first print line: a.
      *    absolute integer; b. LC >= FIRST DETAIL and no body group yet
      *    on the page: "the line immediately following the line
      *    indicated by the value contained in LINE-COUNTER"; LC >=
      *    FIRST DETAIL after a body group: "adding the content of
      *    LINE-COUNTER and the integer of the first LINE NUMBER
      *    clause"; LC < FIRST DETAIL: the FIRST DETAIL line; c. "The
      *    body group is not presented"; d. unpaged: LINE-COUNTER +
      *    integer.
      *  §1985:XIII.3.10.8 GR6 - body group final LINE-COUNTER: a.
      *    absolute NEXT GROUP: last line < integer -> the integer;
      *    otherwise the FOOTING line, "in addition the RWCS places the
      *    NEXT GROUP integer into the saved next group integer
      *    location"; b. relative: sum < FOOTING -> the sum, else
      *    FOOTING; c. NEXT PAGE: FOOTING; d. none: the last line; e.
      *    "LINE-COUNTER is unaffected by the processing of a
      *    nonprintable body group"; f. unpaged: last line + integer.
      *  Fit tests §1985:XIII.3.10.8 GR3 (3a absolute, 3b relative trial
      *    sum against LAST DETAIL, 3c NEXT PAGE, the saved next group
      *    integer moved into LINE-COUNTER after the advance); page
      *    heading LINE 1, final LC 1 (§1985:XIII.3.10.7 GR4).
      *  R-1: PAGE LIMIT 30 HEADING 1 FD 5 LD 20 FOOTING 25. Gnn = the
      *  nth GENERATE, printed in the line; LC = LINE-COUNTER after it.
      *   G01 R  first body, LC 1 < 5 -> line 5 (4b); LC 5 (6d)
      *   G02 R  5 >= 5, body before -> 5 + 1 = 6; LC 6
      *   G03 AR 6 < 9 (3a) -> 9, 10 (4a); 10 < NG 14 -> LC 14 (6a)
      *   G04 Q  15 <= 20 -> 15; 15 + 2 = 17 < 25 -> LC 17 (6b)
      *   G05 W  18; 18 + 8 = 26 >= 25 -> LC 25 (6b)
      *   G06 R  25 + 1 > 20 -> advance, PH2 at 1, line 5; LC 5
      *   G07 NP body on page (3c) -> advance, PH3; 7, 8 (4a); LC 8 (6d)
      *   G08 AS 8 < 9 -> 9, 10; 10 >= NG 6 -> LC 25, saved 6 (6a)
      *   G09 R  26 > 20 -> advance, PH4; saved 6 -> LC 6, trial 7 <=
      *          20; 6 >= 5, no body yet -> line 7 (4b); LC 7
      *   G10 Z  nonprintable: not presented (4c), LC stays 7 (6e)
      *   G11 X  line 8; NEXT GROUP NEXT PAGE -> LC 25 (6c)
      *   G12 R  26 > 20 -> advance, PH5; line 5; LC 5
      *  R-2 unpaged: U LINE PLUS 1 NEXT GROUP PLUS 2, V LINE PLUS 1:
      *   G01 U line 1, LC 3 (6f); G02 V 4 (4d, 6d); G03 U 5, LC 7;
      *   G04 V 8.
      *  FAILS IF any arm of GR4 or GR6 is taken wrongly: each changes a
      *  LINE-COUNTER value or a page/line of the read-back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3602.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3602.txt".
           SELECT CHK ASSIGN TO "g85bf3602.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-1 R-2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-G    PIC 99    VALUE 0.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-ZERO PIC 9     VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-G-E PIC Z9.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 5
                LAST DETAIL 20 FOOTING 25.
       01  PH-1 TYPE PH LINE 1.
           02  COLUMN 1 PIC XX VALUE "PH".
           02  COLUMN 3 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-R TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "R".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-AR TYPE DE NEXT GROUP 14.
           02  LINE 9.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "a".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-AS TYPE DE NEXT GROUP 6.
           02  LINE 9.
               03  COLUMN 1 PIC X VALUE "S".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "s".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-P2 TYPE DE LINE PLUS 1 NEXT GROUP PLUS 2.
           02  COLUMN 1 PIC X VALUE "Q".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-P8 TYPE DE LINE PLUS 1 NEXT GROUP PLUS 8.
           02  COLUMN 1 PIC X VALUE "W".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-NP TYPE DE.
           02  LINE 7 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "N".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "n".
               03  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-NX TYPE DE LINE PLUS 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "X".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-Z TYPE DE.
           02  Z-S PIC 9 SOURCE WS-ZERO.
       RD  R-2.
       01  DE-U TYPE DE LINE PLUS 1 NEXT GROUP PLUS 2.
           02  COLUMN 1 PIC X VALUE "U".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       01  DE-V TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "V".
           02  COLUMN 2 PIC 99 SOURCE WS-G.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY "==== R-1".
           OPEN OUTPUT PRT.
           INITIATE R-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-AR.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-P2.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-P8.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-NP.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-AS.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-Z.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-NX.
           PERFORM SHOW-LC-1.
           ADD 1 TO WS-G.
           GENERATE DE-R.
           PERFORM SHOW-LC-1.
           TERMINATE R-1.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-2".
           MOVE 0 TO WS-G.
           OPEN OUTPUT PRT.
           INITIATE R-2.
           ADD 1 TO WS-G.
           GENERATE DE-U.
           PERFORM SHOW-LC-2.
           ADD 1 TO WS-G.
           GENERATE DE-V.
           PERFORM SHOW-LC-2.
           ADD 1 TO WS-G.
           GENERATE DE-U.
           PERFORM SHOW-LC-2.
           ADD 1 TO WS-G.
           GENERATE DE-V.
           PERFORM SHOW-LC-2.
           TERMINATE R-2.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       SHOW-LC-1.
           MOVE LINE-COUNTER OF R-1 TO WS-LC.
           MOVE WS-G TO WS-G-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G" WS-G-E " LINE-COUNTER " WS-LC-E.
       SHOW-LC-2.
           MOVE LINE-COUNTER OF R-2 TO WS-LC.
           MOVE WS-G TO WS-G-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G" WS-G-E " LINE-COUNTER " WS-LC-E.
       READ-BACK.
           MOVE "N" TO WS-EOF.
           MOVE 0 TO WS-LN.
           MOVE 0 TO WS-I.
           MOVE 1 TO WS-PG.
           MOVE SPACES TO WS-LINE.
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
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-FF
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   ADD 1 TO WS-PG
                   MOVE 0 TO WS-LN
               ELSE
                   IF CHK-REC NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "PAGE " WS-PG-E " LINE " WS-LN-E " ["
                   WS-LINE(1:4)
                   "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85BF3602.
      *>--- test
      *> id: 1985-GR-XIII_3_10_8-6
      *> rules: [1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.8 GR6 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  DL TYPE IS DETAIL
           LINE NUMBER IS 5
           NEXT GROUP IS PLUS 2.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DL.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM LCTEST.
      *>--- test
      *> id: 1985-GR-XIII_3_10_9-3
      *> rules: [1985-GR-XIII.3.10.9-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.10.9 GR3 (PRESENTATION RULES TABLES). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PFOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LINE PIC 99.
       01  WS-LINE-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 24 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 18
           FOOTING 20.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(6) VALUE "DETAIL".
       01  PFG TYPE IS PAGE FOOTING LINE NUMBER IS 22.
           05 COLUMN 1 PIC X(6) VALUE "FOOTER".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PF-SECT SECTION.
           USE BEFORE REPORTING PFG.
       PF-PARA.
           MOVE LINE-COUNTER TO WS-LINE.
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "BEFORE PAGE FOOTING " WS-LINE-E.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           MOVE LINE-COUNTER TO WS-LINE.
           MOVE WS-LINE TO WS-LINE-E
           DISPLAY "AFTER PAGE FOOTING " WS-LINE-E.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PFLINE.
      *>--- test
      *> id: 1985-GR-XIII_3_10_9-4
      *> rules: [1985-GR-XIII.3.10.9-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.10.9 GR4 (PRESENTATION RULES TABLES). A refusal:
      *> the rule forbids line 21 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2284 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 15
           FOOTING 18.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       01  TYPE IS PAGE FOOTING LINE NUMBER IS 19
           NEXT GROUP IS 10.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb6025-page-footing-absolute-past-page-limit-85
      *> rules: [1985-GR-XIII.3.10.9-4]
      *> portable: unverified
      *>---
      *> kb/Work PB6025. 1985:XIII.3.10.9 GR4a: "the NEXT GROUP
      *> integer must not be greater than the line number specified by
      *> integer-1 of the PAGE clause." The page footing ends on line
      *> 19 and NEXT GROUP 21 exceeds the page limit 20: refused at 85
      *> (COBOL2284) by the page footing's own rule, the bound that
      *> COBOL-2002 states for every group (2002 13.16.35.2 SR1). Fails
      *> if the 85 arm leaves an absolute page footing integer past the
      *> page limit unbounded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6025B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb6025b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       01  TYPE PAGE FOOTING LINE 19 NEXT GROUP 21.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRTF.
           STOP RUN.
