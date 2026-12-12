*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1298-control-footing-or-page-not-in-format
*> rules: [FMT-13.18.57.2]
*> portable: unverified
*>---
      *> kb/Work PB1298 - ISO 13.18.57.2 Format 2, rendered: only the CONTROL
      *> HEADING row carries `[ OR PAGE ]`:
      *>   {CONTROL HEADING | CH} [ [ON | FOR] {data-name-1 | FINAL} [OR PAGE] ]
      *>   {CONTROL FOOTING | CF} [ [ON | FOR] {data-name-2 | FINAL} ]
      *>   cite.py: OK  13.18.57.2  (General formats)
      *> A control footing written with OR PAGE is not in the general format, so
      *> the grammar has no phrase for it (the figure note says the CONTROL FOOTING
      *> row "has the same shape but no OR PAGE phrase"): a parse error at every
      *> edition. This pins the shape from the negative side, so a grammar that
      *> shares one operand rule between the two rows cannot slip the phrase onto
      *> the footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1298N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1298N2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  RP CONTROL IS CX PAGE LIMIT IS 20 LINES.
       01  CF1 TYPE CF CX OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "FFF".
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3682_typedef_picture_less_group_usage
*> rules: [GR-13.18.57.4-1, GR-13.18.60.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - 13.18.60.4 GR1: "If the USAGE clause is specified or implied at a group level, it applies only to each elementary
      *> item in the group" (cite.py: OK  13.18.60.4 1)), and 13.18.57.4 GR1: the effect of a TYPE clause is "as though the data
      *> description identified by type-name-1 had been coded in place" (cite.py: OK  13.18.57.4 1)). A group whose members are
      *> picture-less BINARY-LONG items is one such description, so TG and the TYPE subject W both have the two members A and B, each
      *> an integer item (13.18.60.4 GR12) holding what is moved into it. The TYPEDEF used to be refused (COBOL2191, COBOL0881),
      *> and the subject, were it copied before the group's profile was shed, held no members at all (A OF W was undefined).
      *> Each leg can fail: the declaration is refused; W has no member A or B; the two members share one value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE BINARY-LONG.
          05 A.
          05 B.
       01 W TYPE TG.
       01 N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 3 TO A OF W
           MOVE 4 TO B OF W
           ADD A OF W TO B OF W GIVING N
           DISPLAY N
           GOBACK.
END PROGRAM P3682J.
*>--- test
*> id: pb1298_control_heading_or_page
*> rules: [GR-13.18.57.4-6, GR-13.18.57.4-7, FMT-13.18.57.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1298OP.
      *> kb/Work PB1298 + PB1248 - ISO 13.18.57.2 Format 2, rendered:
      *>   {CONTROL HEADING | CH} [ [ON | FOR] {data-name-1 | FINAL} [OR PAGE] ]
      *>   {CONTROL FOOTING | CF} [ [ON | FOR] {data-name-2 | FINAL} ]
      *> ON and FOR are optional words; OR PAGE belongs to the heading.
      *>   cite.py: OK  13.18.57.2  (General formats)
      *> 13.18.57.4 GR6 c): "The OR PAGE phrase causes the associated control
      *> heading to be printed in addition after each page advance, following any
      *> page heading, provided that the page advance did not take place just
      *> before the printing of a control footing at a lower control level."
      *>   cite.py: OK  13.18.57.4 6) c)  (General rules)
      *> 13.18.57.4 GR7 d) 1.: a control heading at the highest OR PAGE level has
      *> the FIRST DETAIL integer as its upper limit, so the reprinted heading is
      *> the first body group on the new page; GR7 d) 3.: the detail follows the
      *> last line of the lowest-level OR PAGE heading.
      *>   cite.py: OK  13.18.57.4 7) d)  (General rules)
      *> Before the phrase had a grammar surface `TYPE CH ON CTL OR PAGE` was a
      *> parse error and nothing reprinted a heading.
      *> DERIVATION: PAGE LIMIT IS 8 LINES FIRST DETAIL 2 (HEADING 1; LAST DETAIL
      *> and FOOTING default to the limit 8). CONTROL IS CTL.
      *>  Page 1: PH at line 1 "PG". First GENERATE (CTL "A"): CH A at FIRST
      *>   DETAIL, line 2 "H=A"; detail 1 at line 3; details 2-6 at lines 4-8.
      *>   LINE-COUNTER is 8.
      *>  7th GENERATE: the detail's trial sum is 8 + 1 = 9 > LAST DETAIL 8, so
      *>   the page fit fails: page advance, PH at line 1, then (GR6 c) the OR
      *>   PAGE heading "H=A" - the first body group on the page, line 2 - then
      *>   detail 7 at line 3 (LINE-COUNTER 3).
      *>  CTL becomes "B", 8th GENERATE: control break. The control footing
      *>   (CF FOR CTL) prints with the PRIOR value, line 4 "F=A"; then the
      *>   control heading for "B", line 5 "H=B"; then detail 8 at line 6. No
      *>   page advance, so no reprint.
      *>  TERMINATE: CF for "B" at line 7 "F=B".
      *> The read-back numbers each physical line of a page; a form feed prints
      *> "(page)" and restarts the numbering. WITHOUT the OR PAGE phrase page 2
      *> would hold PG at line 1 and detail 7 at line 2, with no "H=A".
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1298OP.TXT".
           SELECT CHK ASSIGN TO "PB1298OP.TXT".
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
       01  CTL     PIC X     VALUE "A".
       01  WS-N    PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R CONTROL IS CTL PAGE LIMIT IS 8 LINES FIRST DETAIL 2.
       01  PH-1 TYPE PAGE HEADING.
           02  LINE 1.
               03  COLUMN 1 PIC XX VALUE "PG".
       01  CH-1 TYPE CONTROL HEADING ON CTL OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "H=".
           03  COLUMN 3 PIC X SOURCE CTL.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
           03  COLUMN 3 PIC 9 SOURCE WS-N.
       01  CF-1 TYPE CF FOR CTL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "F=".
           03  COLUMN 3 PIC X SOURCE CTL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           PERFORM 7 TIMES
               ADD 1 TO WS-N
               GENERATE D1
           END-PERFORM.
           MOVE "B" TO CTL.
           ADD 1 TO WS-N.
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
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1298OP.
*>--- test
*> id: pb1270-detail-inside-or-page-heading
*> rules: [GR-13.18.57.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR7 d) 3.: "If the body group is a detail, the upper limit is the line
      *> following the last line of the lowest-level control heading that has an OR PAGE phrase."   cite.py: OK  13.18.35.3 6) c)
      *> and 13.18.57.4 7)  (General rules)
      *> The OR PAGE control heading is printed first on a page, its first line on FIRST DETAIL, 3, and its second on 4; the
      *> detail's upper limit is line 5, and DE LINE 4 lies above it. (OR PAGE is a COBOL 2002 phrase, so the program is refused
      *> for this rule at 2002 and later.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270DETAILINSIDEOR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270DETAILINSIDEOR.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS WN PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  CH1 TYPE CH ON WN OR PAGE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "C".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "C".
       01  D1 TYPE DE LINE 4.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-page-footing-above-footing-plus-1
*> rules: [GR-13.18.57.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR7 e): "The upper limit for a page footing is the line number
      *> obtained by adding 1 to the FOOTING integer."   cite.py: OK  13.18.35.3 6) c) and 13.18.57.4 7)  (General rules)
      *> FOOTING is 12, so the page footing's upper limit is 13; PF LINE 12 lies above it. (13.18.39.4 GR2 g: a page footing
      *> "shall be defined so that it begins after this line".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGEFOOTINGABO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGEFOOTINGABO.rpt".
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
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       01  PF1 TYPE PF LINE 12.
           03  COLUMN 1 PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270_report_or_page_upper_limit
*> rules: [GR-13.18.57.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.57.4 GR7 d) 3. with 13.18.35.3 SR6 c): with an OR PAGE control heading in the report, a detail's
      *> upper limit is "the line following the last line of the lowest-level control heading that has an OR PAGE phrase."
      *> cite.py: OK  13.18.57.4 7)  (General rules)   and   13.18.35.3 6) c)  (Syntax rules)
      *> OR PAGE is a COBOL 2002 phrase of TYPE CONTROL HEADING (13.18.57.2), so this is the introducing-edition witness;
      *> conformance:cases/13.18.57-TYPE/pb1270-detail-inside-or-page-heading is the refused side.
      *> DERIVATION. PAGE LIMIT IS 10 LINES FIRST DETAIL 3 (HEADING 1; LAST DETAIL and FOOTING default to 10, GR3). The control
      *> heading CH1 has two relative lines. The first GENERATE is the first body group of page 1, so the control heading prints
      *> first (13.18.57.4 GR6 c 1.) with its first line on FIRST DETAIL, 3 (13.18.35.4 GR5 b 3.), the second on 4. The detail's
      *> upper limit is the line after that, 5, so DE LINE 5 is ON it, and prints there: page fit succeeds (5 is after the
      *> line-counter 4, GR4 b). No control footing, page heading or footing is defined. Blank lines are not displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1270O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1270O.TXT".
           SELECT CHK ASSIGN TO "PB1270O.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WN PIC 9 VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CONTROL IS WN PAGE LIMIT IS 10 LINES FIRST DETAIL 3.
       01  CH1 TYPE CH ON WN OR PAGE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "C1".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "C2".
       01  D1 TYPE DE LINE 5.
           03  COLUMN 1 PIC X VALUE "D".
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
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1270O.
*>--- test
*> id: l1-type-cf-operand-omitted-final-plus-one
*> rules: [SR-13.18.57.3-11]
*> portable: unverified
*>---
      *> ISO §2023:13.18.57.3 SR11 — "Following CONTROL HEADING or CONTROL
      *> FOOTING, data-name-1, data-name-2, or FINAL may be omitted only
      *> if the CONTROL clause in the corresponding report description
      *> entry contains exactly one operand." FINAL is itself an operand
      *> of the CONTROL clause (SR10: "Each data-name-1, data-name-2, and
      *> FINAL, if specified, shall be the same as one of the operands of
      *> the CONTROL clause"), so CONTROL IS FINAL CX has TWO operands and
      *> the operand-less TYPE CF shall be refused. With CONTROL IS FINAL
      *> alone, or CONTROL IS CX alone, the same TYPE CF is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TCF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "l1tcf2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX PIC X(3) VALUE "AAA".
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS FINAL CX
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 CF-G TYPE CF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) SOURCE IS CX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: l1-type-ch-operand-omitted-two-controls
*> rules: [SR-13.18.57.3-11]
*> portable: unverified
*>---
      *> ISO §2023:13.18.57.3 SR11 — "Following CONTROL HEADING or CONTROL
      *> FOOTING, data-name-1, data-name-2, or FINAL may be omitted only
      *> if the CONTROL clause in the corresponding report description
      *> entry contains exactly one operand." R-1's CONTROL clause has
      *> TWO operands (CX major, CY minor), so the operand-less TYPE CH
      *> cannot select a control level and shall be refused. Everything
      *> else is conforming: both controls are working-storage items with
      *> no OCCURS (§2023:13.18.16.3 SR2/SR3), and the report has a DETAIL body
      *> group (§2023:13.18.57.3 SR15). Writing TYPE CH CX (or CY) is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TCH2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "l1tch2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX PIC X(3) VALUE "AAA".
       01 CY PIC X(3) VALUE "BBB".
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS CX CY
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 CH-G TYPE CH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) SOURCE IS CX.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb1298-or-page-without-page-limit
*> rules: [SR-13.18.57.3-12]
*> portable: unverified
*>---
      *> kb/Work PB1298 - ISO 13.18.57.3 SR12: "PAGE HEADING and PAGE FOOTING and
      *> the OR PAGE phrase are allowed only if a PAGE clause that defines the
      *> page limit is specified in the report description entry."
      *>   cite.py: OK  13.18.57.3 12)  (Syntax rules)
      *> The phrase is legal syntax (13.18.57.2) - the RD below has no PAGE
      *> clause, so no page limit, so the OR PAGE phrase is refused. The PH and PF
      *> legs of the rule were already screened; the OR PAGE leg had no phrase to
      *> screen.
      *> No edition changes the rule, so all four reject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1298N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1298N1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  RP CONTROL IS CX.
       01  CH1 TYPE CH CX OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "HHH".
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1299-two-page-footings
*> rules: [SR-13.18.57.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR13: "REPORT HEADING, PAGE HEADING, REPORT FOOTING, and PAGE FOOTING may each appear no more
      *> than once in any given report description."   cite.py: OK  13.18.57.3 13)  (Syntax rules)
      *> Two PAGE FOOTING groups: the run-time slot of the type holds one, so the second silently REPLACED the first and its lines were lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOPAGEFOOTINGS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOPAGEFOOTINGS.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE PF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE PF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-two-page-headings
*> rules: [SR-13.18.57.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR13: "REPORT HEADING, PAGE HEADING, REPORT FOOTING, and PAGE FOOTING may each appear no more
      *> than once in any given report description."   cite.py: OK  13.18.57.3 13)  (Syntax rules)
      *> Two PAGE HEADING groups: the run-time slot of the type holds one, so the second silently REPLACED the first and its lines were lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOPAGEHEADINGS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOPAGEHEADINGS.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1299-two-report-footings
*> rules: [SR-13.18.57.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR13: "REPORT HEADING, PAGE HEADING, REPORT FOOTING, and PAGE FOOTING may each appear no more
      *> than once in any given report description."   cite.py: OK  13.18.57.3 13)  (Syntax rules)
      *> Two REPORT FOOTING groups: the run-time slot of the type holds one, so the second silently REPLACED the first and its lines were lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1299TWOREPORTFOOTINGS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1299TWOREPORTFOOTINGS.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE RF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
       01  G2 TYPE RF LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
