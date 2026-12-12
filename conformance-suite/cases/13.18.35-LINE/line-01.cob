      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1221-line-prefix-not-printed
      *> rules: [FMT-13.18.35.2]
      *> portable: unverified
      *>---
      *> kb/Work PB1221. ISO/IEC 1989:2023 13.18.35.2 Format 1 (the PDF
      *> diagram rendered) prints the LINE clause's keyword prefix as
      *> the three-way brace {LINE NUMBER IS | LINE NUMBERS ARE |
      *> LINES ARE} (cite.py: OK 13.18.35.2 "NUMBERS"). LINES IS pairs
      *> the plural spelling with IS, which no alternative prints, so
      *> the parser refuses it (COBOL0001), as it refuses LINES NUMBER
      *> IS and LINE NUMBER ARE. 13.18.35.3 SR2 ("LINE and LINES are
      *> synonyms", cite.py: OK 13.18.35.3 2)) gives the two words one
      *> meaning, not each other's companions. The positive twin is
      *> conformance:cases/13.18.14-COLUMN/pb1221_report_keyword_prefixes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1221NL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1221nl.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINES IS PLUS 1.
             03 COLUMN 5 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb5242-line-next-page-85
      *> rules: [FMT-13.18.35.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.15.2 prints `LINE NUMBER IS {integer-1 [ON NEXT
      *> PAGE] | PLUS integer-2}`; NEXT PAGE with no integer is the
      *> third alternative ISO/IEC 1989:2002 13.16.33.1 Format 1 adds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DETAIL LINE NEXT PAGE.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5078-group-cannot-fit-page
      *> rules: [GR-13.18.35.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.8.3 SR9: "All report groups must be described such that they can be presented on one page."
      *> (cite.py: OK). The page is two lines (PAGE LIMIT 2, FIRST DETAIL 1, LAST DETAIL 2) and the detail is three LINE PLUS 1 lines,
      *> so no page holds it. COBOL-2002 and later make it a run-time condition (2023:13.18.35.4 GR2: EC-REPORT-PAGE-LIMIT), and
      *> this program does not generate the report.
      *> conformance:pb5078-group-cannot-fit-page-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078CN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078CN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 2 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "A".
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "B".
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5078-group-cannot-fit-page-legal
      *> rules: [GR-13.18.35.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.8.3 SR9: "All report groups must be described such that they can be presented on one page."
      *> (cite.py: OK). The page is two lines (PAGE LIMIT 2, FIRST DETAIL 1, LAST DETAIL 2) and the detail is three LINE PLUS 1 lines,
      *> so no page holds it. COBOL-2002 and later make it a run-time condition (2023:13.18.35.4 GR2: EC-REPORT-PAGE-LIMIT), and
      *> this program does not generate the report.
      *> conformance:pb5078-group-cannot-fit-page is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078CL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078CL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 2 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "A".
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "B".
           05  LINE NUMBER IS PLUS 1 COLUMN NUMBER IS 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5078CL.
      *>--- test
      *> id: pb6778_report_footing_next_page_empty_page
      *> rules: [GR-13.18.35.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB6778 - a report footing whose first LINE clause has
      *> NEXT PAGE, when the current page holds no report group.
      *> §2023:13.18.35.4 GR5a (cite.py: OK; §2002:13.16.33.3 GR5a the
      *> same): "the first line is printed beginning on a new page",
      *> whatever the page holds, and a page advance increments
      *> PAGE-COUNTER (§2023:14.9.16.4 GR6d, cite.py: OK).
      *> §1985:XIII.3.10.10 GR3c (cite.py: OK) instead "directs that the
      *> report footing report group is presented on a page on which no
      *> other report group has been presented", and §1985:XIII.3.5.5
      *> GR5 (cite.py: OK) grows PAGE-COUNTER only "each time the report
      *> writer control system executes a page advance".
      *> DERIVATION. Each report is a summary report (GENERATE of the
      *> report name only; §1985:XIII.4.3.4 GR1, cite.py: OK), so no
      *> body group is ever presented. RF is LINE 3 ON NEXT PAGE.
      *>   RA: nothing is presented before the footing. COBOL-85: page 1
      *>   holds no report group, so the footing is presented on it:
      *>   PAGE-COUNTER 1, LINE-COUNTER 3. COBOL-2002 and later: the
      *>   advance is taken: PAGE-COUNTER 2, LINE-COUNTER 3.
      *>   RB: TERMINATE presents the page footing (LINE 8) on page 1
      *>   first (§1985:XIII.3.10.10 GR1a, cite.py: OK: "If a page
      *>   footing report group has been presented on the page to which
      *>   the report is currently positioned"), so page 1 holds another
      *>   report group and the footing advances at every edition:
      *>   PAGE-COUNTER 2, LINE-COUNTER 3.
      *>   RC: the report heading is NEXT GROUP NEXT PAGE, alone on page 1
      *>   (§1985:XIII.3.10.6 GR4c, §2023:13.18.37.4 GR3c, cite.py: OK),
      *>   and page 2 holds nothing. COBOL-85: the footing is presented on
      *>   page 2: PAGE-COUNTER 2. COBOL-2002 and later: it begins a new
      *>   page, page 3: PAGE-COUNTER 3. LINE-COUNTER 3 at every edition.
      *> Each leg can fail: an advance at COBOL-85 makes RA's PAGE-COUNTER
      *> 2 and RC's 3; a missing advance from 2002 on makes them 1 and
      *> 2; RB fails at any edition that keeps the footing beside the
      *> page footing (PAGE-COUNTER 1, LINE-COUNTER 8 or above).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6778RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "PB6778A.TXT".
           SELECT FB ASSIGN TO "PB6778B.TXT".
           SELECT FC ASSIGN TO "PB6778C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA REPORT IS RA.
       FD  FB REPORT IS RB.
       FD  FC REPORT IS RC.
       WORKING-STORAGE SECTION.
       01  WS-PC   PIC Z9.
       01  WS-LC   PIC Z9.
       REPORT SECTION.
       RD  RA CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  DA TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DA".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFA".
       RD  RB CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  DB TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DB".
       01  TYPE PAGE FOOTING LINE 8.
           02  COLUMN 1 PIC XXX VALUE "PFB".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFB".
       RD  RC CONTROL IS FINAL
                PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 6 FOOTING 7.
       01  TYPE REPORT HEADING LINE 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RHC".
       01  DC TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DC".
       01  TYPE REPORT FOOTING LINE 3 ON NEXT PAGE.
           02  COLUMN 1 PIC XXX VALUE "RFC".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FA FB FC.
           INITIATE RA RB RC.
           GENERATE RA. GENERATE RB. GENERATE RC.
           TERMINATE RA RB RC.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           DISPLAY "RA PC " WS-PC " LC " WS-LC.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           DISPLAY "RB PC " WS-PC " LC " WS-LC.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           DISPLAY "RC PC " WS-PC " LC " WS-LC.
           CLOSE FA FB FC.
           EXIT PROGRAM.
       END PROGRAM PB6778RF.
      *>--- test
      *> id: pb484_report_line_placement
      *> rules: [GR-13.18.35.4-5, GR-13.18.35.4-6, GR-13.18.35.4-7, GR-13.18.35.4-8, GR-13.18.39.4-1, GR-13.18.39.4-2]
      *> accept: [85, 2002]
      *>---
      *> ⛔ A REPORT LINE NUMBER IS A PAGE LINE NUMBER, AND LINE 1 IS THE FIRST LINE OF THE FILE
      *> (kb/Work PB484). Before this, every line of every report printed ONE LINE TOO LOW: the engine
      *> translated line number n into n line advances from a page whose print stream was already resting
      *> ON line 1, so an unpaged report whose first body group is LINE PLUS 1 opened with a blank line.
      *>
      *> THE RULES, in the order this program exercises them.
      *>
      *> §2023:14.9.21.4 GR1b — "LINE-COUNTER is set to zero." INITIATE leaves the counter at 0.
      *>
      *> §2023:13.18.39.4 GR2a — "If integer-1 is not specified, the report consists of a single page of
      *> indefinite length": `RD R-FL.` with no PAGE clause is an UNPAGED report, so §2023:13.18.35.4 GR5c —
      *> "If the first LINE NUMBER clause of the report group is relative and the report is not divided
      *> into pages, the report group's first line number is obtained by adding integer-2 to the current
      *> value of the report's LINE-COUNTER" — governs every one of its body groups. (GR5 b) 3's FIRST
      *> DETAIL arm cannot apply: an unpaged report has no page regions. §2023:13.18.35.3 SR5 is why every LINE
      *> clause here is relative: "If the report is not divided into pages, all its LINE clauses shall be
      *> relative.")
      *>
      *> §2023:13.18.35.4 GR6 — "the report's LINE-COUNTER is set equal to that line number and the line is now
      *> printed on the page at that vertical location" — is the sentence that makes the line NUMBER a
      *> physical PAGE POSITION, and GR7's "Any unoccupied lines on the page result in a blank line" fixes
      *> how many blank lines separate two printed ones.
      *>
      *> DERIVATION, line by line. LINE-COUNTER starts at 0.
      *>   GENERATE DET-A  — first LINE clause relative, unpaged ⇒ GR5 c): 0 + 1 = 1. FIRST prints on the
      *>                     FIRST line of the file, with nothing above it. LINE-COUNTER = 1 (GR6).
      *>   GENERATE DET-B  — GR5 c): 1 + 2 = 3 ⇒ SECOND on line 3, line 2 unoccupied ⇒ blank (GR7).
      *>                     Its second LINE clause is subsequent, so §2023:13.18.35.4 GR7b applies:
      *>                     3 + 1 = 4 ⇒ MORE on line 4. LINE-COUNTER = 4.
      *>   GENERATE DET-C  — GR5 c): 4 + 3 = 7 ⇒ THIRD on line 7, lines 5 and 6 blank (GR7).
      *>   §2023:13.18.35.4 GR8 — "The final line number for the report group is given by the value contained in
      *>                     the report's LINE-COUNTER when the last line of the report group has been
      *>                     printed" ⇒ LINE-COUNTER = 7, read through §2023:8.4.3.15.3 SR1 (the procedure
      *>                     division may reference it wherever an integer data item may appear).
      *> TERMINATE prints nothing: the report has no CONTROL, no page footing and no report footing.
      *>
      *> THE READ-BACK NUMBERS EVERY PHYSICAL LINE, blanks included — that is the whole point, and it is
      *> why this golden cannot use the blank-skipping reader the other report goldens share. A second
      *> SELECT over the same file with a one-character record reassembles the bytes at any edition.
      *> (ORGANIZATION LINE SEQUENTIAL — §2023:12.4.5.10.3 GR2, "The LINE SEQUENTIAL phrase specifies that the
      *> file organization is line sequential" — would pin the content just as well, but the compiler gates
      *> it at 2023, construct `file-organization-line-sequential-2023`, and Report Writer is a COBOL-85
      *> facility, so this golden runs at the placement rule's own introducing edition.)
      *> The last report line carries no trailing newline, so the loop flushes it after end-of-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB484RLP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb484rlp.txt".
           SELECT CHK ASSIGN TO "pb484rlp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-FL.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LC   PIC 9999  VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LC-E PIC ZZZ9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-FL.
       01  DET-A TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(6) VALUE "FIRST".
       01  DET-B TYPE DE.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X(6) VALUE "SECOND".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(6) VALUE "MORE".
       01  DET-C TYPE DE LINE PLUS 3.
           03  COLUMN 1 PIC X(6) VALUE "THIRD".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-FL.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-C.
           MOVE LINE-COUNTER IN R-FL TO WS-LC.
           TERMINATE R-FL.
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
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE-COUNTER=[" WS-LC-E "]".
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
           ADD 1 TO WS-LN.
           MOVE WS-LN TO WS-LN-E
           DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:6) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB484RLP.
      *>--- test
      *> id: pb5853_unpaged_first_line_zero
      *> rules: [GR-13.18.35.4-5, GR-13.18.35.4-6, GR-13.18.35.4-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> output-file: {name: pb5853c.txt, expected: pb5853_unpaged_first_line_zero.exp}
      *>---
      *> A report not divided into pages whose first report group
      *> begins LINE PLUS 0 prints that line on line 0 (kb/Work
      *> PB5853). The rules, each cite.py --check OK:
      *> §2023:14.9.21.4 GR1 - "LINE-COUNTER is set to zero."
      *> §2023:13.18.35.3 SR3 - "Integer-2 may be zero."
      *> §2023:13.18.35.4 GR5c - in a report not divided into pages
      *> the first line number is "obtained by adding integer-2 to
      *> the current value of the report's LINE-COUNTER".
      *> §2023:13.18.35.4 GR6 - LINE-COUNTER is set to that number.
      *> §2023:13.18.35.4 GR8 - the final line number is the value of
      *> LINE-COUNTER after the group's last line.
      *> Derivation: RH1 is printed by the first GENERATE: R on
      *> 0 + 0 = 0. D1: A on 0 + 1 = 1, B on 1 + 2 = 3, LINE-COUNTER
      *> 3. D2: C on 3 + 1 = 4, LINE-COUNTER 4. Why it can fail: an
      *> engine that will not print line 0 moves R to line 1 and
      *> prints 004 and 005.
      *> The file: line 0 rests on the device's first physical line,
      *> the later lines keep the relative spacing: R, A, blank, B, C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5853C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5853c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-LC PIC 9(3).
       REPORT SECTION.
       RD  R1.
       01  RH1 TYPE REPORT HEADING.
           05  LINE PLUS 0.
               10  COLUMN 1 PIC X VALUE "R".
       01  D1 TYPE DETAIL.
           05  LINE PLUS 1.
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
           GENERATE D1.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY "LC1 " W-LC.
           GENERATE D2.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY "LC2 " W-LC.
           TERMINATE R1.
           CLOSE PRTF.
           GOBACK.
       END PROGRAM PB5853C.
      *>--- test
      *> id: l1c16_report_lines_synonym
      *> rules: [SR-13.18.35.3-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.35.3 SR2 — LINES is a synonym of LINE in the
      *>   report-writer
      *> LINE clause (single absolute, relative, and multiple operands)
      *> SR2 "LINE and LINES are synonyms."
      *>   cite.py: OK  §2023:13.18.35.3 SR2  (Syntax rules)
      *> Every LINE clause below is spelled LINES, so each must behave
      *>   exactly
      *> as the LINE spelling the general rules describe:
      *> GR5 a) first LINE clause absolute: first line number =
      *>   integer-1.
      *> GR5 b) 3. relative first clause of a body group that is not the
      *>   first
      *>   on the page: LINE-COUNTER + integer-2.
      *> GR7 a)/b) subsequent clause: absolute -> integer-1; relative ->
      *>   LINE-COUNTER + integer-2.
      *> GR9 "A multiple LINE clause is functionally equivalent to a
      *>   LINE
      *>   clause with a single operand, together with a simple OCCURS
      *>     clause
      *>   whose integer is equal to the number of operands"
      *>   cite.py: OK  §2023:13.18.35.4 GR9  (General rules)
      *> GR7 "Any unoccupied lines on the page result in a blank line."
      *>   cite.py: OK  §2023:13.18.35.4 GR7b  (General rules)
      *> REPORT R: PAGE LIMIT 12, HEADING 1, FIRST DETAIL 3, LAST DETAIL
      *>   10.
      *> DERIVATION (LC = LINE-COUNTER; INITIATE sets LC 0):
      *>  GENERATE DE-A (first body group: no page fit test):
      *>    "LINES 3."          absolute -> line 3 "A"        LC 3
      *>    "LINES ARE PLUS 2." relative -> 3 + 2 = line 5 "a" LC 5
      *>  GENERATE DE-M: first clause absolute 7 > LC 5 -> fit succeeds
      *>    (GR4 b)); "LINES ARE 7 9" = two lines (GR9): line 7 "M",
      *>    line 9 "M"; LC 9
      *>  GENERATE DE-R: "LINES + 1" relative, fit 9 + 1 = 10 <= LAST
      *>    DETAIL
      *>    10 -> line 10 "R"; LC 10
      *>  Lines 1, 2, 4, 6, 8 are unoccupied -> blank.
      *> The read-back numbers each physical line of the page (a form
      *>   feed only
      *> restarts the numbering and shows nothing) and prints its first
      *>   2
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C16R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1C16R.TXT".
           SELECT CHK ASSIGN TO "L1C16R.TXT".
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
       REPORT SECTION.
       RD  R PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
              LAST DETAIL 10.
       01  DE-A TYPE DE.
           02  LINES 3.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINES ARE PLUS 2.
               03  COLUMN 1 PIC X VALUE "a".
       01  DE-M TYPE DE.
           02  LINES ARE 7 9.
               03  COLUMN 1 PIC X VALUE "M".
       01  DE-R TYPE DE.
           02  LINES + 1.
               03  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE-A.
           GENERATE DE-M.
           GENERATE DE-R.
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
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:2) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM L1C16R.
      *>--- test
      *> id: pb5079-page-footing-relative-first-line
      *> rules: [SR-13.18.35.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.15.3 SR9: "The first LINE NUMBER clause specified within a PAGE FOOTING report group must be an
      *> absolute LINE NUMBER clause." (cite.py: OK). FOOT is a page footing whose only LINE clause is LINE NUMBER IS PLUS 1. COBOL-2002
      *> and later place a relative first line of a page footing from the FOOTING integer (2023:13.18.35.4 GR5 b) 4.).
      *> conformance:pb5079-page-footing-relative-first-line-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079AN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079AN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES FOOTING 17.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  FOOT TYPE IS PAGE FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-page-footing-relative-first-line-legal
      *> rules: [SR-13.18.35.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.15.3 SR9: "The first LINE NUMBER clause specified within a PAGE FOOTING report group must be an
      *> absolute LINE NUMBER clause." (cite.py: OK). FOOT is a page footing whose only LINE clause is LINE NUMBER IS PLUS 1. COBOL-2002
      *> and later place a relative first line of a page footing from the FOOTING integer (2023:13.18.35.4 GR5 b) 4.).
      *> conformance:pb5079-page-footing-relative-first-line is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079AL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079AL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES FOOTING 17.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  FOOT TYPE IS PAGE FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079AL.
      *>--- test
      *> id: pb1270_report_page_region_boundaries
      *> rules: [SR-13.18.35.3-6, SR-13.18.39.3-5, SR-13.18.39.3-6, GR-13.18.39.4-1, GR-13.18.39.4-4, GR-13.18.57.4-7, GR-13.18.57.4-8, 1985-SR-XIII.3.8.3-3, 1985-SR-XIII.3.8.3-4, 1985-SR-XIII.3.8.3-5, 1985-SR-XIII.3.8.3-6, 1985-SR-XIII.3.8.3-7, 1985-GR-XIII.3.8.4-4, 1985-GR-XIII.3.10.2-p4, 1985-GR-XIII.3.10.6-1, 1985-GR-XIII.3.10.9-1, 1985-GR-XIII.3.10.9-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1270 + PB1222 - the LEGAL side of ISO 13.18.39.3 SR5/SR6 and 13.18.35.3 SR6 c): every group on the boundary of
      *> the region its TYPE allows. conformance:negative/pb1270-* are the refused side.
      *> 13.18.39.3 SR6: the integers "shall be in ascending order, with equality allowed."   cite.py: OK  13.18.39.3 6)
      *> 13.18.35.3 SR6 c): no absolute line "above the upper limit or below the lower limit allowed for the report group."
      *>   cite.py: OK  13.18.35.3 6) c)  (Syntax rules)
      *> The limits are 13.18.57.4 GR7 and GR8. cite.py: OK  13.18.57.4 7)  and  13.18.57.4 8) c)  (General rules)
      *> Nothing here is newer than COBOL-85.
      *> DERIVATION. PAGE LIMIT 12, HEADING 2, FIRST DETAIL 4, LAST DETAIL 9, FOOTING 9: ascending, LAST DETAIL = FOOTING (equality
      *> allowed), both below the page limit. The report heading's upper limit is HEADING, 2 (GR7 a): RH LINE 2 is ON it. The page
      *> heading's lower limit is FIRST DETAIL - 1 = 3 (GR8 c) and, with a report heading on the same page, its upper limit is the
      *> line after the report heading's last line, also 3 (GR7 b): PH LINE 3 is ON both. The detail's limits are FIRST DETAIL 4 and
      *> LAST DETAIL 9 (GR7 c, GR8 e): LINE 4 and LINE 9 are ON them, in increasing order. The page footing's upper limit is
      *> FOOTING + 1 = 10 (GR7 e): PF LINE 10 is ON it. The report footing follows the page footing on LINE 11 (GR7 g).
      *> GENERATE D1 prints RH (the first GENERATE), then PH, then D1 on the same page; TERMINATE prints PF and RF. Blank lines are
      *> not displayed, so: RH on 2, PH on 3, D1 on 4 and 9, PF on 10, RF on 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1270P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1270P.TXT".
           SELECT CHK ASSIGN TO "PB1270P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 4
           LAST DETAIL 9 FOOTING 9.
       01  RH1 TYPE RH LINE 2.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH1 TYPE PH LINE 3.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DE.
           03  LINE 4.
               05  COLUMN 1 PIC X(2) VALUE "D1".
           03  LINE 9.
               05  COLUMN 1 PIC X(2) VALUE "D9".
       01  PF1 TYPE PF LINE 10.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF1 TYPE RF LINE 11.
           03  COLUMN 1 PIC X(2) VALUE "RF".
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
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1270P.
