      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3751-page-limit-mixed-alternatives
      *> rules: [FMT-13.18.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3751 - the negative half of
      *> pb3751_page_limit_optional_words. The bracket
      *> [ LIMIT IS | LIMITS ARE ] (13.18.39.2, PDF p468) is a CHOICE of
      *> two stacked alternatives, and its words are optional only
      *> within the alternative chosen (8.3.2.4.3, "Within each
      *> format"; 5.2.6.2: "one of the alternatives contained within
      *> the brackets may be explicitly specified").
      *>   OK  5.2.6.2  (Brackets)
      *> PAGE LIMIT ARE
      *> takes LIMIT from the first and ARE from the second, which no
      *> choice spells, so relaxing the words must not admit it. No
      *> edition prints the bracket otherwise: all four refuse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3751N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB3751N1.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT ARE 3 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb5242-page-forms-85
      *> rules: [FMT-13.18.39.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.8.2 prints `PAGE [LIMIT IS | LIMITS ARE]
      *> integer-1 [LINE | LINES]` and the phrases HEADING, FIRST
      *> DETAIL, LAST DETAIL and FOOTING with no IS: no page width.
      *> ISO/IEC 1989:2002 13.16.37.1 adds `integer-2 {COLS |
      *> COLUMNS}`; 80 COLUMNS below is that width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242g.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES
           80 COLUMNS.
       01  DA TYPE DETAIL LINE PLUS 1.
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
      *> id: pb3751_page_limit_optional_words
      *> rules: [FMT-13.18.39.2, GR-13.18.39.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB3751 - every spelling of the PAGE clause's
      *> [ LIMIT IS | LIMITS ARE ] bracket sets the same page limit.
      *>
      *> THE RULE. The printed 13.18.39.2 format (PDF p468) underlines
      *> PAGE alone: LIMIT, IS, LIMITS and ARE are optional words.
      *> 8.3.2.4.3: "Within each format, uppercase words that are not
      *>   underlined are called optional words and may be specified at
      *>   the user's option with no effect on the semantics of the
      *>   format."
      *>   OK  8.3.2.4.3  (Optional words)
      *> So once an alternative of the bracket is chosen, either of its
      *> words may be left out: PAGE IS 3 and PAGE ARE 3 are the same
      *> clause as PAGE LIMIT IS 3. The grammar demanded LIMIT before IS
      *> and LIMITS before ARE, and refused both (COBOL0001).
      *> The negative half: pb3751-page-limit-mixed-alternatives (a word
      *> of each alternative is no spelling of either).
      *>
      *> DERIVATION. Every report below has page limit 3 and one detail
      *> group of one LINE PLUS 1 line; only the bracket differs (R7
      *> also omits LINES, the integer-1-alone arm of the brace).
      *> 13.18.39.4 GR3 a) HEADING 1, b) FIRST DETAIL 1, d) LAST DETAIL
      *>   "equal to the page limit given by integer-1", 3.
      *>   OK  13.18.39.4 3) b)  /  3) d)  (General rules)
      *> 13.18.35.4 GR5 b) 3.: the first body group on a page goes on
      *>   "the line ... given by the FIRST DETAIL integer", line 1.
      *>   OK  13.18.35.4 5) b) 3.  (General rules)
      *> 13.18.35.4 GR4: "If the trial sum is less than or equal to the
      *>   lower limit for the report group, the page fit is declared
      *>   successful"; 13.18.57.4 GR8 e) the lower limit of a detail is
      *>   the LAST DETAIL line, 3. Trials 2 and 3 fit; the fourth
      *>   GENERATE's trial 4 does not, so a page advance precedes it.
      *>   OK  13.18.35.4 4)  /  13.18.57.4 8) e)  (General rules)
      *> 8.4.3.15.4 GR2: PAGE-COUNTER starts at 1 and "its value is
      *>   updated by 1 during each page advance".
      *>   OK  8.4.3.15.4 2)  (General rules)
      *> Each line is "<report> <PAGE-COUNTER>/<LINE-COUNTER>" after one
      *> GENERATE, so every report prints 1/ 1 1/ 2 1/ 3 2/ 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3751PG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "PB3751P1.RPT".
           SELECT P2 ASSIGN TO "PB3751P2.RPT".
           SELECT P3 ASSIGN TO "PB3751P3.RPT".
           SELECT P4 ASSIGN TO "PB3751P4.RPT".
           SELECT P5 ASSIGN TO "PB3751P5.RPT".
           SELECT P6 ASSIGN TO "PB3751P6.RPT".
           SELECT P7 ASSIGN TO "PB3751P7.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R1.
       FD P2 REPORT IS R2.
       FD P3 REPORT IS R3.
       FD P4 REPORT IS R4.
       FD P5 REPORT IS R5.
       FD P6 REPORT IS R6.
       FD P7 REPORT IS R7.
       WORKING-STORAGE SECTION.
       01 PC PIC 9.
       01 LC PIC 99.
       01  PC-E PIC X.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE 3 LINES.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R2 PAGE LIMIT 3 LINES.
       01 D2 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R3 PAGE LIMIT IS 3 LINES.
       01 D3 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R4 PAGE IS 3 LINES.
       01 D4 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R5 PAGE LIMITS 3 LINES.
       01 D5 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R6 PAGE LIMITS ARE 3 LINES.
       01 D6 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R7 PAGE ARE 3.
       01 D7 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1 P2 P3 P4 P5 P6 P7.
           INITIATE R1 R2 R3 R4 R5 R6 R7.
           PERFORM G1 4 TIMES.
           PERFORM G2 4 TIMES.
           PERFORM G3 4 TIMES.
           PERFORM G4 4 TIMES.
           PERFORM G5 4 TIMES.
           PERFORM G6 4 TIMES.
           PERFORM G7 4 TIMES.
           TERMINATE R1 R2 R3 R4 R5 R6 R7.
           CLOSE P1 P2 P3 P4 P5 P6 P7.
           EXIT PROGRAM.
       G1.
           GENERATE D1.
           MOVE PAGE-COUNTER OF R1 TO PC.
           MOVE LINE-COUNTER OF R1 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R1 " PC-E "/" LC-E.
       G2.
           GENERATE D2.
           MOVE PAGE-COUNTER OF R2 TO PC.
           MOVE LINE-COUNTER OF R2 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R2 " PC-E "/" LC-E.
       G3.
           GENERATE D3.
           MOVE PAGE-COUNTER OF R3 TO PC.
           MOVE LINE-COUNTER OF R3 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R3 " PC-E "/" LC-E.
       G4.
           GENERATE D4.
           MOVE PAGE-COUNTER OF R4 TO PC.
           MOVE LINE-COUNTER OF R4 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R4 " PC-E "/" LC-E.
       G5.
           GENERATE D5.
           MOVE PAGE-COUNTER OF R5 TO PC.
           MOVE LINE-COUNTER OF R5 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R5 " PC-E "/" LC-E.
       G6.
           GENERATE D6.
           MOVE PAGE-COUNTER OF R6 TO PC.
           MOVE LINE-COUNTER OF R6 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R6 " PC-E "/" LC-E.
       G7.
           GENERATE D7.
           MOVE PAGE-COUNTER OF R7 TO PC.
           MOVE LINE-COUNTER OF R7 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R7 " PC-E "/" LC-E.
       END PROGRAM PB3751PG.
      *>--- test
      *> id: pb1270_report_relative_first_boundaries
      *> rules: [GR-13.18.39.4-1, GR-13.18.39.4-2, GR-13.18.39.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1270 (residue) - the LEGAL side of ISO 13.18.39.4 GR1/GR2: RELATIVE first lines on the boundary of the region
      *> their TYPE allows. conformance:negative/pb1270-*-relative-* are the refused side.
      *> PAGE LIMIT 12, HEADING 2, FIRST DETAIL 5, LAST DETAIL 9, FOOTING 9 (ascending; 13.18.39.3 SR6).
      *> 13.18.35.4 GR5 b) fixes where a relative first line prints: a report heading, and a page heading with no report heading
      *> before it, on HEADING + integer-2 - 1; the first body group on a page on FIRST DETAIL; a page footing on FOOTING +
      *> integer-2; a report footing after a page footing on LINE-COUNTER + integer-2 (a page heading after a report heading the
      *> same). GR2 c): no line higher than HEADING (2): RH PLUS 1 prints ON it. GR2 d): the report heading and page heading
      *> terminate before FIRST DETAIL (5): PH PLUS 1 after RH prints on 3. GR2 g): a page footing begins after FOOTING (9):
      *> PF PLUS 1 prints on 10, its second line PLUS 1 on 11. GR2 a): nothing below the page limit (12): RF PLUS 1 after the
      *> page footing prints ON 12. D1 prints on FIRST DETAIL 5 (GR5 b 3.), its second line PLUS 4 on 9 = LAST DETAIL.
      *> The page footing's RELATIVE first line is COBOL-2002's: 1985:XIII.3.15.3 SR9 requires it absolute (kb/Work PB5079).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1270R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1270R.TXT".
           SELECT CHK ASSIGN TO "PB1270R.TXT".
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
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01  RH1 TYPE RH LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH1 TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "D1".
           03  LINE PLUS 4.
               05  COLUMN 1 PIC X(2) VALUE "D9".
       01  PF1 TYPE PF.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "PF".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "P2".
       01  RF1 TYPE RF LINE PLUS 1.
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
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1270R.
      *>--- test
      *> id: l1c20_page_clause_defaults
      *> rules: [GR-13.18.39.4-3]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.39.4 GR3 — the PAGE clause's default HEADING,
      *> FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL and FOOTING
      *> integers, every arm, observed through page advances.
      *>
      *> THE RULES.
      *> §2023:13.18.39.4 GR3: "If integer-1 is specified and any of the
      *>   following phrases is omitted, a default value for the
      *>   associated integer is supplied as follows:
      *>   a) If HEADING is omitted, integer-3 will be 1.
      *>   OK  §2023:13.18.39.4 GR3a  (General rules)
      *>   b) If FIRST DETAIL is omitted, integer-4 will be equal to
      *>   integer-3.
      *>   OK  §2023:13.18.39.4 GR3b  (General rules)
      *>   c) If LAST CONTROL HEADING is omitted, integer-5 will be
      *>   equal to integer-6, if LAST DETAIL is specified, or equal
      *>   to integer-7, if FOOTING is specified, or otherwise equal to
      *>   the page limit given by integer-1.
      *>   OK  §2023:13.18.39.4 GR3c  (General rules)
      *>   d) If LAST DETAIL is omitted, integer-6 will be equal to
      *>   integer-7, if FOOTING is specified, or otherwise equal to
      *>   the page limit given by integer-1.
      *>   OK  §2023:13.18.39.4 GR3d  (General rules)
      *>   e) If FOOTING is omitted, integer-7 will be equal to
      *>   integer-6, if LAST DETAIL is specified, or otherwise equal
      *>   to the page limit given by integer-1."
      *>   OK  §2023:13.18.39.4 GR3d  (General rules)  [cite.py files the
      *>   flattened e) text under the d) label; the text is e)]
      *> The observation machinery:
      *> §2023:13.18.35.4 GR4c: relative page fit - the trial sum is
      *>   LINE-COUNTER plus each LINE's integer-2; "If the trial sum
      *>   is less than or equal to the lower limit for the report
      *>   group, the page fit is declared successful", otherwise a
      *>   page advance precedes the group.
      *>   OK  §2023:13.18.35.4 GR4  (General rules)
      *> §2023:13.18.57.4 GR8: lower limits d) "for a control heading is the
      *>   line given by the LAST CONTROL HEADING integer" e) "for a
      *>   detail is the line given by the LAST DETAIL integer" f)
      *>   "for a control footing is the line given by the FOOTING
      *>   integer".
      *>   OK  §2023:13.18.57.4 GR8d  /  8) e)  /  8) f)  (General rules)
      *> §2023:13.18.35.4 GR5b 3.: "if that report group is the first body
      *>   group to be printed on the current page, the line number is
      *>   given by the FIRST DETAIL integer"; otherwise LINE-COUNTER
      *>   plus integer-2.
      *>   OK  §2023:13.18.35.4 GR5b.3  (General rules)
      *> §2023:8.4.3.15.4 GR2: PAGE-COUNTER starts at 1 and "its value is
      *>   updated by 1 during each page advance"; GR4: "The value of
      *>   LINE-COUNTER after the printing of a report group is the
      *>   same as the line number of the last line printed".
      *>   OK  §2023:8.4.3.15.4 GR2  /  4)  (General rules)
      *> §2023:14.9.16.4 GR4c: the first GENERATE prints "each control
      *>   heading ... in order from major to minor" before the
      *>   detail; GR5 a): at a later control break "each control
      *>   footing and control heading is printed, if defined, up to
      *>   the level of the control break".
      *>   OK  §2023:14.9.16.4 GR4a  (cite.py label; the text is 4) c))
      *>   OK  §2023:14.9.16.4 GR5a  (General rules)
      *> Every group here is one LINE PLUS 1 line. Each output line is
      *> "<report> <PAGE-COUNTER>/<LINE-COUNTER>" after one GENERATE.
      *>
      *> DERIVATION.
      *> R1  PAGE LIMIT 10 FOOTING 4 (DE only). a) HEADING 1, b) FIRST
      *>     DETAIL 1, d) LAST DETAIL = FOOTING 4. Details on lines
      *>     1..4; the 5th: trial 5 > 4 -> advance, line 1 of page 2.
      *>     R1 1/ 1 1/ 2 1/ 3 1/ 4 2/ 1 2/ 2.
      *> R2  PAGE LIMIT 10 LAST DETAIL 4 (CF K2 + DE). e) FOOTING =
      *>     LAST DETAIL 4. Details 1..4; K2 changes: CF trial 5 > 4
      *>     -> advance, CF on line 1 of page 2, DE on line 2.
      *>     R2 1/ 1 1/ 2 1/ 3 1/ 4 2/ 2.  (FOOTING 10 would give CF on
      *>     line 5 of page 1, DE on page 2 line 1: 2/ 1.)
      *> R3  PAGE LIMIT 10 LAST DETAIL 6 FOOTING 8 (CH K3 + DE).
      *>     c) LAST CH = LAST DETAIL 6. First GENERATE: CH line 1,
      *>     DE line 2; details 3..6; K3 changes: CH trial 7 > 6 ->
      *>     advance, CH line 1, DE line 2 of page 2.
      *>     R3 1/ 2 1/ 3 1/ 4 1/ 5 1/ 6 2/ 2.  (8 would give 2/ 1.)
      *> R4  PAGE LIMIT 10 FOOTING 5 (CH K4 + DE). c) LAST CH =
      *>     FOOTING 5 (d) LAST DETAIL 5 too). CH 1, DE 2..5; K4
      *>     changes: CH trial 6 > 5 -> advance.
      *>     R4 1/ 2 1/ 3 1/ 4 1/ 5 2/ 2.  (10 would give 2/ 1.)
      *> R5  PAGE LIMIT 6 (CH K5 + DE). c) LAST CH = 6, d) LAST
      *>     DETAIL = 6. CH 1, DE 2..5; K5 changes: CH trial 6 <= 6
      *>     fits on line 6; DE trial 7 > 6 -> advance, page 2 line 1;
      *>     five more details on lines 2..6 (6 fits: d)); the next:
      *>     trial 7 > 6 -> page 3 line 1.
      *>     R5 1/ 2 1/ 3 1/ 4 1/ 5 2/ 1 2/ 2 2/ 3 2/ 4 2/ 5 2/ 6 3/ 1.
      *> R6  PAGE LIMIT 6 (CF K6 + DE). e) FOOTING = 6. DE 1..5; K6
      *>     changes: CF trial 6 <= 6 fits on line 6; DE trial 7 > 6
      *>     -> advance, page 2 line 1.
      *>     R6 1/ 1 1/ 2 1/ 3 1/ 4 1/ 5 2/ 1.  (a FOOTING below 6
      *>     would advance for the CF instead: 2/ 2.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "L1C20K1.RPT".
           SELECT P2 ASSIGN TO "L1C20K2.RPT".
           SELECT P3 ASSIGN TO "L1C20K3.RPT".
           SELECT P4 ASSIGN TO "L1C20K4.RPT".
           SELECT P5 ASSIGN TO "L1C20K5.RPT".
           SELECT P6 ASSIGN TO "L1C20K6.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD P1 REPORT IS R1.
       FD P2 REPORT IS R2.
       FD P3 REPORT IS R3.
       FD P4 REPORT IS R4.
       FD P5 REPORT IS R5.
       FD P6 REPORT IS R6.
       WORKING-STORAGE SECTION.
       01 K2 PIC 9 VALUE 1.
       01 K3 PIC 9 VALUE 1.
       01 K4 PIC 9 VALUE 1.
       01 K5 PIC 9 VALUE 1.
       01 K6 PIC 9 VALUE 1.
       01 PC PIC 9.
       01 LC PIC 99.
       01  PC-E PIC X.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 LINES FOOTING 4.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R2 PAGE LIMIT 10 LINES LAST DETAIL 4
             CONTROLS ARE K2.
       01 D2 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       01 F2 TYPE CF K2 LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "F".
       RD R3 PAGE LIMIT 10 LINES LAST DETAIL 6 FOOTING 8
             CONTROLS ARE K3.
       01 H3 TYPE CH K3 LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "H".
       01 D3 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R4 PAGE LIMIT 10 LINES FOOTING 5
             CONTROLS ARE K4.
       01 H4 TYPE CH K4 LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "H".
       01 D4 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R5 PAGE LIMIT 6 LINES
             CONTROLS ARE K5.
       01 H5 TYPE CH K5 LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "H".
       01 D5 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       RD R6 PAGE LIMIT 6 LINES
             CONTROLS ARE K6.
       01 D6 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       01 F6 TYPE CF K6 LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P1 P2 P3 P4 P5 P6.
           INITIATE R1 R2 R3 R4 R5 R6.
           PERFORM G1 6 TIMES.
           PERFORM G2 4 TIMES.
           MOVE 2 TO K2.
           PERFORM G2.
           PERFORM G3 5 TIMES.
           MOVE 2 TO K3.
           PERFORM G3.
           PERFORM G4 4 TIMES.
           MOVE 2 TO K4.
           PERFORM G4.
           PERFORM G5 4 TIMES.
           MOVE 2 TO K5.
           PERFORM G5 7 TIMES.
           PERFORM G6 5 TIMES.
           MOVE 2 TO K6.
           PERFORM G6.
           TERMINATE R1 R2 R3 R4 R5 R6.
           CLOSE P1 P2 P3 P4 P5 P6.
           EXIT PROGRAM.
       G1.
           GENERATE D1.
           MOVE PAGE-COUNTER OF R1 TO PC.
           MOVE LINE-COUNTER OF R1 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R1 " PC-E "/" LC-E.
       G2.
           GENERATE D2.
           MOVE PAGE-COUNTER OF R2 TO PC.
           MOVE LINE-COUNTER OF R2 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R2 " PC-E "/" LC-E.
       G3.
           GENERATE D3.
           MOVE PAGE-COUNTER OF R3 TO PC.
           MOVE LINE-COUNTER OF R3 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R3 " PC-E "/" LC-E.
       G4.
           GENERATE D4.
           MOVE PAGE-COUNTER OF R4 TO PC.
           MOVE LINE-COUNTER OF R4 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R4 " PC-E "/" LC-E.
       G5.
           GENERATE D5.
           MOVE PAGE-COUNTER OF R5 TO PC.
           MOVE LINE-COUNTER OF R5 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R5 " PC-E "/" LC-E.
       G6.
           GENERATE D6.
           MOVE PAGE-COUNTER OF R6 TO PC.
           MOVE LINE-COUNTER OF R6 TO LC.
           MOVE PC TO PC-E
           MOVE LC TO LC-E
           DISPLAY "R6 " PC-E "/" LC-E.
       END PROGRAM L1C20K.
      *>--- test
      *> id: pb5242_report_description_2002_forms
      *> rules: [SR-13.18.39.3-1, GR-13.18.39.4-2, FMT-13.18.39.2, FMT-13.18.12.2, GR-13.18.12.4-1, SR-13.18.63.3-17]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - the 2002 forms of the report description that
      *> COBOL-85 does not have, written together and run: CODE IS, the
      *> page width, IS before a PAGE phrase's integer, the DE and CH
      *> abbreviations, the LAST CONTROL HEADING phrase and the VALUES
      *> spelling. Each is refused at --std 85 (COBOL0900; the refusals
      *> pb5242-*-85). RULES (cite.py --check, each OK):
      *> 13.18.39.3 SR1: "FIRST DE is synonymous with FIRST DETAIL, LAST
      *>   CH is synonymous with LAST CONTROL HEADING".
      *> 13.18.39.4 GR2 b): "Integer-2 is the page width."
      *> 13.18.12.4 GR1: "literal-1 or identifier-1 is automatically
      *>   placed in the first characters of each logical record written
      *>   to the report file for this report."
      *> 13.18.63.3 SR17: "The words VALUE and VALUES are equivalent."
      *> DERIVATION. The page is lines 1-6: HEADING 1, FIRST DETAIL 2,
      *> LAST DETAIL 4, FOOTING 5. The page heading prints on line 1, so
      *> the three details print on lines 2, 3 and 4, each showing the
      *> LINE-COUNTER of its line. The fourth detail would start on line
      *> 5, below LAST DETAIL (13.18.39.4 GR2 f)), so the page advances:
      *> the page footing prints on its absolute line 6; page 2 opens
      *> with the page heading (PAGE-COUNTER 2), the detail on line 2.
      *> TERMINATE prints the page footing of page 2. Every printed line
      *> starts with the code AB (GR1); line 5 has no report line. Each
      *> leg fails if a form is misread: DE or CH read as another phrase
      *> moves the details, a lost width or IS shifts nothing but a lost
      *> CODE drops AB, and VALUES ARE not taken as VALUE prints no PH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242p.txt".
           SELECT CHK ASSIGN TO "pb5242p.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-A.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-A CODE IS "AB"
           PAGE LIMIT IS 6 LINES 12 COLUMNS HEADING IS 1
           FIRST DE 2 LAST CH 3 LAST DE IS 4 FOOTING 5.
       01  PH-G TYPE PH LINE 1.
           02  COLUMN 1 PIC XX VALUES ARE "PH".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
           02  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  PF-G TYPE PF LINE 6.
           02  COLUMN 1 PIC XX VALUE "PF".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-A.
           GENERATE DE-A.
           GENERATE DE-A.
           GENERATE DE-A.
           GENERATE DE-A.
           TERMINATE R-A.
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
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN CHK-REC = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "---- PAGE ----"
                   MOVE 0 TO WS-LN
               WHEN CHK-REC = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:6) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5242P.
      *>--- test
      *> id: pb5078-page-limit-four-digits
      *> rules: [SR-13.18.39.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.8.3 SR2: "Integer-1 must not exceed three significant digits in length." (cite.py: OK).
      *> PAGE LIMIT IS 1000 has four. COBOL-2002 and later bound the limit at 9999 (2023:13.18.39.3 SR5), so it compiles there.
      *> conformance:pb5078-page-limit-four-digits-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078BN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078BN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 1000 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5078-page-limit-four-digits-legal
      *> rules: [SR-13.18.39.3-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.8.3 SR2: "Integer-1 must not exceed three significant digits in length." (cite.py: OK).
      *> PAGE LIMIT IS 1000 has four. COBOL-2002 and later bound the limit at 9999 (2023:13.18.39.3 SR5), so it compiles there.
      *> conformance:pb5078-page-limit-four-digits is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078BL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078BL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 1000 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5078BL.
