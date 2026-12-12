*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4109-level-01-multiple-line
*> rules: [GR-13.15.4-3, SR-13.18.35.3-10, GR-13.18.35.4-9]
*> accept: [2002]
*> portable: unverified
*>---
*> ⛔ A MULTIPLE LINE CLAUSE ON A LEVEL-01 REPORT GROUP ENTRY IS ONE REPORT GROUP WITH SEVERAL REPORT LINES
*> (kb/Work PB4109). The compiler replayed the entry once per LINE operand, and at level 01 every replay opened
*> another report group of the same name, so GENERATE of the group was refused with a false COBOL1920 ("report
*> group is described in more than one report description entry") although the source describes it once.
*>
*> THE RULE. ISO/IEC 1989:2023 §2023:13.18.35.3 SR10: "If more than one integer-1 or integer-2 operand is specified,
*> the clause is referred to as a multiple LINE clause" and its additional rules a) to d) state no level
*> restriction; the only one about another clause (d) is "An OCCURS clause shall not also be present in the same
*> entry". §2023:13.18.35.4 GR9 gives its meaning: "A multiple LINE clause is functionally equivalent to a LINE clause
*> with a single operand, together with a simple OCCURS clause whose integer is equal to the number of operands
*> of the LINE clause, except that the multiple LINE clause allows the report lines to be defined at unequal
*> vertical intervals." The equivalence is of FUNCTION (the report lines it defines), not of syntax: the OCCURS
*> clause's own syntax rules do not carry over (SR25 would demand a STEP phrase of every absolute multiple LINE
*> clause, and none exists), so §2023:13.18.38.3 SR1a's bar on an OCCURS clause at level 01 is not a bar on this
*> clause, and the entry is a repeating entry (§2023:13.15.4 GR3) whose subtree supplies each report line's content.
*>
*> DERIVATION OF THE EXPECTED OUTPUT. The report has no heading groups; D-ABS is the chronologically first body
*> group since the INITIATE, so no page fit test takes place (§2023:13.18.35.4 GR4) and its first line is given by
*> GR5a, the first LINE clause being absolute: integer-1 = 3. GR7a puts the next line at integer-1 = 5. The
*> successive VALUE operands go to the successive repetitions (§2023:13.18.63.4 GR23): A on line 3, B on line 5.
*> D-REL is a body group that is not the first, so the page fit test applies (GR4c): the first LINE clause is
*> relative, the trial sum is LINE-COUNTER (5) plus integer-2 of the one subsequent LINE clause (3) = 8, not
*> past the lower limit 20 (§2023:13.18.57.4), so the fit is successful. Its first line is LINE-COUNTER + integer-2
*> = 5 + 2 = 7 (GR5b3) and the next is 7 + 3 = 10 (GR7b): C on line 7, D on line 10.
*>
*> THE READ-BACK IS BYTE-WISE AND NUMBERS THE LINES (as pb565_report_vertical_repetition): a one-character
*> record on a second SELECT over the same file reassembles the newline-delimited report at every edition, and
*> each printed line is shown with the page line it landed on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4109L1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb4109l1.txt".
           SELECT CHK ASSIGN TO "pb4109l1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-L01.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE 0.
       01  WS-L    PIC 99 VALUE 1.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-L01 PAGE LIMIT 20 LINES.
       01  D-ABS TYPE DE LINE NUMBERS ARE 3 5.
           02  COLUMN 1 PIC X(1) VALUE "A" "B".
       01  D-REL TYPE DE LINE PLUS 2 PLUS 3.
           02  COLUMN 1 PIC X(1) VALUE "C" "D".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-L01.
           GENERATE D-ABS.
           GENERATE D-REL.
           TERMINATE R-L01.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY WS-L " [" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB4109L1.
*>--- test
*> id: pb1130_report_sum_size_line_overlap
*> rules: [GR-13.18.35.4-3, GR-13.18.54.4-2, GR-13.18.54.4-4, GR-14.9.16.4-8, GR-14.9.21.4-1, GR-14.9.46.4-5]
*> accept: [2002]
*> portable: unverified
*>---
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
      *> kb/Work PB1130 - the report engine's two missing exception
      *> mechanisms: a SUM counter's size error indicator, and a
      *> nonfatal report exception that GENERATE raises and resumes
      *> after.
      *>
      *> R-S - THE SIZE ERROR INDICATOR (checking OFF for SUM-SIZE).
      *> "Each entry containing a SUM clause establishes an independent
      *> sum counter and size error indicator."
      *>   cite.py: OK  §2023:13.18.54.4 GR1  (General rules)
      *> "Each addition is tested for size error"
      *>   cite.py: OK  §2023:13.18.54.4 GR3  (General rules)
      *> "If the associated size error indicator is set, an
      *> EC-REPORT-SUM-SIZE exception condition is set to exist and the
      *> printable item is filled with spaces"
      *>   cite.py: OK  §2023:13.18.54.4 GR4  (General rules)
      *> "All sum counters and all size error indicators are set to
      *> zero"   (INITIATE)
      *>   cite.py: OK  §2023:14.9.21.4 GR1a  (General rules)
      *> DERIVATION. The counter has the two digits of PIC 99 (GR1).
      *> The first GENERATE adds 60; the second adds 60 again, and 120
      *> does not fit: a size error, so the counter keeps 60 and its
      *> indicator is set. TERMINATE prints CF FINAL with the indicator
      *> set, so the printable item is SPACES: "S=  " (the defect
      *> printed the high-order-truncated "S=20"). The file is reopened
      *> EXTEND, and the second INITIATE unsets the indicator and zeroes the counter, so one GENERATE
      *> of 5 prints "S=05".
      *>
      *> R-O - A NONFATAL EXCEPTION RAISED BY GENERATE, AND ITS RESUME.
      *> "If this rule is violated the EC-REPORT-LINE-OVERLAP exception
      *> condition is set to exist and the results are undefined."
      *>   cite.py: OK  §2023:13.18.35.4 GR3  (General rules)
      *> "execution resumes at the next report item, line, or report
      *> group"   (GENERATE)
      *>   cite.py: OK  §2023:14.9.16.4 GR8  (General rules)
      *> "If any two or more absolute lines are defined using line
      *> numbers that are not in increasing numerical order, they shall
      *> each be subject to a different PRESENT WHEN clause."
      *>   cite.py: OK  §2023:13.18.35.3 SR6a  (Syntax rules)
      *> DERIVATION. DET-O's LINE 5 and LINE 3 are legal (each has its
      *> own PRESENT WHEN), and with WS-K = 2 both are present, so the
      *> group violates GR3 at run time. "O5" prints on line 5 (the
      *> first body group on the page, absolute). LINE 3 is above the
      *> line already printed: EC-REPORT-LINE-OVERLAP is raised (its
      *> checking is ON), the declarative runs ("OVERLAP" + the
      *> EXCEPTION-STATUS name), and GENERATE resumes at the next line
      *> - there is none in DET-O, so "O3" is never printed, and
      *> LINE-COUNTER still names line 5, the last line printed
      *> (§2023:13.18.35.4 GR1). DET-P (LINE PLUS 1) passes the page fit
      *> test and prints "P" on line 6. The defect raised nothing,
      *> pushed "O3" down to line 6, and "P" to line 7.
      *> Only non-blank lines are displayed, with their line number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1130SO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRS ASSIGN TO "pb1130s.txt".
           SELECT PRO ASSIGN TO "pb1130o.txt".
           SELECT CHS ASSIGN TO "pb1130s.txt".
           SELECT CHO ASSIGN TO "pb1130o.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRS REPORT IS R-S.
       FD  PRO REPORT IS R-O.
       FD  CHS.
       01  CHS-REC PIC X.
       FD  CHO.
       01  CHO-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 99    VALUE 60.
       01  WS-K    PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-C    PIC X     VALUE SPACE.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-S CONTROL IS FINAL.
       01  DET-S TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-N.
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "S=".
           02  COLUMN 3 PIC 99 SUM WS-N.
       RD  R-O PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DET-O TYPE DE.
           02  LINE 5 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "O5".
           02  LINE 3 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "O3".
       01  DET-P TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "P".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRS.
           INITIATE R-S.
           GENERATE DET-S.
           GENERATE DET-S.
           TERMINATE R-S.
           CLOSE PRS.
           OPEN EXTEND PRS.
           MOVE 5 TO WS-N.
           INITIATE R-S.
           GENERATE DET-S.
           TERMINATE R-S.
           CLOSE PRS.
           OPEN OUTPUT PRO.
           INITIATE R-O.
           MOVE 2 TO WS-K.
           GENERATE DET-O.
           GENERATE DET-P.
           TERMINATE R-O.
           CLOSE PRO.
           DISPLAY "R-S".
           OPEN INPUT CHS.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHS
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHS-REC TO WS-C
                              PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHS.
           PERFORM END-FILE.
           DISPLAY "R-O".
           MOVE "N" TO WS-EOF.
           OPEN INPUT CHO.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHO
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHO-REC TO WS-C
                              PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHO.
           PERFORM END-FILE.
           GOBACK.
       TAKE-BYTE.
           IF WS-C = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF WS-C NOT = X"0D" AND WS-C NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE WS-C TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       END-FILE.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           MOVE 0 TO WS-LN.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1130SO.
*>--- test
*> id: pb3964-report-plus-symbol-85
*> rules: [SR-13.18.35.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3964 - ANSI X3.23-1985 prints the relative LINE operand as the word PLUS alone. ISO/IEC 1989:2002
      *> Annex F.2 item 115 (post-ballot text v200112.txt line 44269) lists "PLUS or MINUS can be the symbol '+' or '-',
      *> respectively". LINE + 1 below writes the symbol, so at --std 85 it is refused with COBOL0900 (construct
      *> report-plus-symbol-2002, VCR row 7.45). The 2023 text, 13.18.35.3 SR1 (cite.py: OK 13.18.35.3 1), is "PLUS
      *> and + are synonyms."; the 2002 positives are 8.4.3.15-Report-counters/pb957_next_group_forms (LINE and NEXT
      *> GROUP). No MINUS operand exists in any 2023 relative format, so the '-' half of the item names nothing to gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3964N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3964N2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE + 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb4109-level-01-multiple-line-at-85
*> rules: [SR-13.18.35.3-10]
*> portable: unverified
*>---
*> ⛔ THE MULTIPLE LINE CLAUSE ENTERED AT COBOL-2002 AT EVERY LEVEL, THE FIRST ONE INCLUDED (kb/Work PB4109; the
*> level-03 twin is pb565-report-multiple-line-at-85). ISO/IEC 1989:2023 §2023:13.18.35.3 SR10: "If more than one
*> integer-1 or integer-2 operand is specified, the clause is referred to as a multiple LINE clause", stated with
*> no level restriction. The COBOL-85 LINE clause took ONE operand, so a COBOL-85 compilation shall name the
*> edition rather than print one line: construct `report-multi-line-2002`, diagnostic COBOL0900. Above 85 the
*> same entry compiles and prints M on page lines 2 and 4 (pb4109-level-01-multiple-line).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4109L85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4109l85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-L85.
       REPORT SECTION.
       RD  R-L85 PAGE LIMIT IS 20 LINES.
       01  D-L85 TYPE DE LINE 2 4.
           02  COLUMN 1 PIC X(1) VALUE "M".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-L85.
           GENERATE D-L85.
           TERMINATE R-L85.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb565-report-multiple-line-at-85
*> rules: [SR-13.18.35.3-10]
*> portable: unverified
*>---
*> ⛔ THE MULTIPLE LINE CLAUSE ENTERED AT COBOL-2002 (kb/Work PB565), WITH THE REST OF THE REPEATING-ENTRY
*> FAMILY. ISO/IEC 1989:2023 §2023:13.18.35.3 SR10 defines it — "If more than one integer-1 or integer-2 operand is
*> specified, the clause is referred to as a multiple LINE clause" — and §2023:13.18.35.4 GR9 makes it "functionally
*> equivalent to a LINE clause with a single operand, together with a simple OCCURS clause whose integer is
*> equal to the number of operands of the LINE clause, except that the multiple LINE clause allows the report
*> lines to be defined at unequal vertical intervals". The COBOL-85 LINE clause took ONE operand, which is why
*> the whole family gates together here: `report-occurs-2002`, `report-multi-line-2002`, the multiple/relative
*> COLUMN forms, VARYING and PRESENT WHEN.
*>
*> So a COBOL-85 compilation shall name the edition rather than silently print one line: construct
*> `report-multi-line-2002`, diagnostic COBOL0900. Above 85 the same source compiles and prints M on page
*> lines 2, 4 and 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565L85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb565l85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-L85.
       REPORT SECTION.
       RD  R-L85 PAGE LIMIT IS 20 LINES.
       01  D-L85 TYPE DE.
           03  LINE 2 4 7.
               05  COLUMN 1 PIC X(1) VALUE "M".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-L85.
           GENERATE D-L85.
           TERMINATE R-L85.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb565-multiple-line-with-occurs
*> rules: [SR-13.18.35.3-10, SR-13.18.38.3-26]
*> portable: unverified
*>---
*> ⛔ A MULTIPLE LINE CLAUSE AND AN OCCURS CLAUSE MAY NOT SHARE AN ENTRY (kb/Work PB565). ISO/IEC 1989:2023
*> §2023:13.18.35.3 SR10d: "An OCCURS clause shall not also be present in the same entry." The rule is what keeps
*> §2023:13.15.4 GR3's repetition count single-valued: §2023:13.18.35.4 GR9 already reads the multiple LINE clause AS "a
*> simple OCCURS clause whose integer is equal to the number of operands of the LINE clause", so an entry
*> carrying both would name two different repetition counts for one entry and §2023:13.18.63.3 SR35's operand-count
*> screen would have no answer.
*>
*> Diagnostic COBOL2199, the LINE clause syntax-rule family. Dropping either clause makes the source
*> conforming: `LINE 2 4 7.` prints three lines, `LINE 2 OCCURS 3 TIMES STEP 8.` prints lines 2, 10 and 18.
*> (STEP 8 rather than STEP 2 so that §2023:13.18.38.3 SR26 — integer-3 shall prevent two consecutive repetitions
*> overlapping, and the three LINE operands span six lines — does not also fire and mask the rule under test.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565MLO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb565mlo.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-MLO.
       REPORT SECTION.
       RD  R-MLO PAGE LIMIT IS 20 LINES.
       01  D-MLO TYPE DE.
           03  LINE 2 4 7 OCCURS 3 TIMES STEP 8.
               05  COLUMN 1 PIC X(1) VALUE "M".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-MLO.
           GENERATE D-MLO.
           TERMINATE R-MLO.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1002-line-beyond-page-limit
*> rules: [SR-13.18.35.3-3]
*> portable: unverified
*>---
*> A LINE NUMBER BEYOND THE PAGE LIMIT (kb/Work PB1002). ISO/IEC 1989:2023 §2023:13.18.35.3 SR3: "Neither
*> integer-1 nor integer-2 shall exceed the page limit, or 9999 if the report is not divided into pages."
*> PAGE LIMIT 10 with LINE 20 compiled clean before PB1002, and the engine then printed the line on a page
*> that has no line 20. A rule of every edition: the single-operand LINE clause is COBOL-85 syntax.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1002PL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1002-line-beyond-page-limit.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES.
       01  DE-1 TYPE DETAIL LINE 20.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1002-unpaged-absolute-line
*> rules: [SR-13.18.35.3-5]
*> portable: unverified
*>---
*> AN ABSOLUTE LINE IN A REPORT THAT IS NOT DIVIDED INTO PAGES (kb/Work PB1002). ISO/IEC 1989:2023
*> §2023:13.18.35.3 SR5: "If the report is not divided into pages, all its LINE clauses shall be relative." The RD
*> has no PAGE clause, so the report is one page of indefinite length (§2023:13.18.39.4 GR2a) and LINE 3 names a
*> line of no page. It compiled clean before PB1002. A rule of every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1002UA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1002-unpaged-absolute-line.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1002-unpaged-next-page
*> rules: [SR-13.18.35.3-5]
*> portable: unverified
*>---
*> A BARE `ON NEXT PAGE` LINE OPERAND IN A REPORT THAT IS NOT DIVIDED INTO PAGES (kb/Work PB1001 + PB1002).
*> ISO/IEC 1989:2023 §2023:13.18.35.3 SR5: "If the report is not divided into pages, all its LINE clauses shall be
*> relative." The relative FORM is `{PLUS|+} integer-2` (SR3: "Integer-2 specifies a relative line number"), and
*> the bare operand is not it - the reading §2023:13.18.37.3 SR3 gives NEXT GROUP NEXT PAGE ("only the relative form of
*> the clause may be specified"); a report of one page of indefinite length (§2023:13.18.39.4 GR2a) has no next page
*> to begin. A DETERMINATION (docs/CONFORMANCE.md, the LINE NEXT PAGE block). Rejected at every edition: the
*> report writer is not edition-gated (docs/VERSION_CHANGE_REFERENCE.md row 130d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1002UN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1002-unpaged-next-page.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DETAIL LINE NEXT PAGE.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1222-absolute-line-after-relative
*> rules: [SR-13.18.35.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.35.3 SR6 e): "If the description of any absolute line appears later than that of a relative
      *> line, they shall each be subject to a different PRESENT WHEN clause."   cite.py: OK  13.18.35.3 6) e)  (Syntax rules)
      *> LINE 8 is described after LINE PLUS 1, and neither is subject to a PRESENT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222ABSOLUTELINEAF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222ABSOLUTELINEAF.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 8.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-line-out-of-order
*> rules: [SR-13.18.35.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.35.3 SR6 a): "If any two or more absolute lines are defined using line numbers that are not
      *> in increasing numerical order, they shall each be subject to a different PRESENT WHEN clause."
      *> cite.py: OK  13.18.35.3 6) a)  (Syntax rules)
      *> LINE 7 then LINE 6, neither subject to a PRESENT WHEN clause. The report printed B above A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222LINEOUTOFORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222LINEOUTOFORDER.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 6.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-line-overlap
*> rules: [SR-13.18.35.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.35.3 SR6 b): "If any two or more lines, or groups of lines, overlap each other, they shall
      *> each be subject to a different PRESENT WHEN clause."   cite.py: OK  13.18.35.3 6) b)  (Syntax rules)
      *> Two absolute lines with the same number. (A relative line with an integer-2 of zero is excepted from overlap by
      *> 13.18.35.4 GR3.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222LINEOVERLAP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222LINEOVERLAP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
