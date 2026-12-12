      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_8_2
      *> rules: [1985-FMT-XIII.3.8.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.8.2 (THE PAGE CLAUSE). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL5506 there; a compiler that accepts it fails. Placed from
      *> written and run by the triage of the drafts that did not match
      *> (a suspect draft corrected) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES HEADING FIRST DETAIL 5.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_8_4-1
      *> rules: [1985-GR-XIII.3.8.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.8.4 GR1 (THE PAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  R
           CONTROL IS FINAL
           PAGE LIMIT 12 LINES
           HEADING 2
           FIRST DETAIL 4
           LAST DETAIL 5
           FOOTING 7.
       01  TYPE IS REPORT HEADING LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 2.
           05  COLUMN 1 PIC X(5) VALUE "TOTAL".
       01  TYPE IS PAGE FOOTING LINE NUMBER IS 12.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DL-USE SECTION.
           USE BEFORE REPORTING DL.
       DL-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           TERMINATE R.
           PERFORM SHOW-POSITION.
           CLOSE RPT.
           EXIT PROGRAM.
       SHOW-POSITION.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PAGE " WS-PC-E " LINE " WS-LC-E.
       END PROGRAM PAGECL.
      *>--- test
      *> id: w85_l1c20_page_clause_defaults
      *> rules: [1985-GR-XIII.3.8.4-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c20_page_clause_defaults, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:XIII.3.8.4 GR2 "If the PAGE clause is specified
      *>     the following implicit values are assumed for any"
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
       PROGRAM-ID. L1C20K85.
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
       END PROGRAM L1C20K85.
      *>--- test
      *> id: g85_bf37_01
      *> rules: [1985-SR-XIII.3.8.3-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.8.3 SR1 - the HEADING, FIRST DETAIL, LAST DETAIL
      * and FOOTING phrases written in reverse order (FOOTING 9, LAST
      * DETAIL 7, FIRST DETAIL 5, HEADING 3) must still bind integer-2
      * to 5 to their own phrases; each value is pinned by one line:
      *   BEFORE 03       HEADING 3 (RH LINE PLUS 1 at 1+(3-1), its
      *                   final LINE-COUNTER, seen by USE BEFORE
      *                   REPORTING on the first detail)
      *   PAGE 01 LINE 05 FIRST DETAIL 5 (LINE-COUNTER 3 < 5)
      *   PAGE 01 LINE 06, PAGE 01 LINE 07  trial sums 6, 7 <= LAST
      *                   DETAIL 7
      *   PAGE 02 LINE 05 trial sum 8 > LAST DETAIL 7: page advance
      *   PAGE 02 LINE 09 NEXT GROUP NEXT PAGE puts FOOTING 9 in
      *                   LINE-COUNTER
      * A phrase bound to the wrong integer, or one phrase dropped to
      * its default, moves at least one of these numbers.
      * Derivation: §1985:XIII.4.3.4 GR5 (the RH is processed
      * before the first detail), §1985:XIII.3.10.6 GR3b and GR5d
      * (RH line 1+(3-1)=3, LINE-COUNTER 3), §1985:XIII.4.9.4 GR4
      * (USE runs just before D1 is produced), §1985:XIII.3.10.8
      * GR3b, GR4b, GR6d and GR6c, §1985:XIII.3.5.6 GR4 and
      * §1985:XIII.3.5.5 GR5 (page advance: LINE-COUNTER 0,
      * PAGE-COUNTER 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3701.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "G85BF3701.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-PC PIC 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  R
           PAGE LIMIT IS 12 LINES
           FOOTING 9
           LAST DETAIL 7
           FIRST DETAIL 5
           HEADING 3.
       01  TYPE IS REPORT HEADING LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  D1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "FIRST".
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       01  DN TYPE IS DETAIL LINE NUMBER IS PLUS 1
               NEXT GROUP IS NEXT PAGE.
           05  COLUMN 1 PIC X(4) VALUE "LAST".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-USE SECTION.
           USE BEFORE REPORTING D1.
       D1-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R.
           GENERATE D1.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DL.
           PERFORM SHOW-POSITION.
           GENERATE DN.
           PERFORM SHOW-POSITION.
           TERMINATE R.
           CLOSE RPT.
           EXIT PROGRAM.
       SHOW-POSITION.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PAGE " WS-PC-E " LINE " WS-LC-E.
       END PROGRAM G85BF3701.
      *>--- test
      *> id: 1985-SR-XIII_3_8_3-2
      *> rules: [1985-SR-XIII.3.8.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.8.3 SR2 (THE PAGE CLAUSE). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2744 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGETEST.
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
           PAGE LIMIT IS 1000 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_8_3-8
      *> rules: [1985-SR-XIII.3.8.3-8]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.8.3 SR8 (THE PAGE CLAUSE). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2199 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGRULE.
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
           FIRST DETAIL 5
           LAST DETAIL 15
           FOOTING 18.
       01  TYPE IS PAGE HEADING LINE NUMBER IS 6.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "LINE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5981-report-heading-past-first-detail-85
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.6-2]
      *> portable: unverified
      *>---
      *> A refusal at 85 (kb/Work PB5981), the other side of
      *> pb5981_report_heading_lower_limit_first_detail_85. A report
      *> heading not on a page by itself is confined to the lines from
      *> HEADING to FIRST DETAIL minus 1: §1985:XIII.3.8.3 SR8a, "to
      *> the line number specified by integer-3 minus 1", and
      *> §1985:XIII.3.10.6 GR2a (each cite.py --check OK). With
      *> FIRST DETAIL 8 that is line 7, and RH1's LINE 8 lies below
      *> it, so WiseOwl refuses the program with COBOL2199, naming the
      *> lower limit 7 and the 1985 rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5981B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5981b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 HEADING 1 FIRST DETAIL 8.
       01  RH1 TYPE REPORT HEADING.
           05  LINE 8.
               10  COLUMN 1 PIC X VALUE "R".
       01  PH1 TYPE PAGE HEADING.
           05  LINE 3.
               10  COLUMN 1 PIC X VALUE "P".
       01  D1 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
      *>--- test
      *> id: pb5981_report_heading_lower_limit_first_detail_85
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.6-2]
      *> accept: [85]
      *>---
      *> At 85 a report heading that is not on a page by itself may
      *> reach the line before FIRST DETAIL, whatever the page
      *> heading's lines (kb/Work PB5981). §1985:XIII.3.8.3 SR8a: it
      *> "must be defined such that it can be presented in the
      *> vertical subdivision of the page that extends from the line
      *> number specified by integer-2 to the line number specified by
      *> integer-3 minus 1"; §1985:XIII.3.10.6 GR2a: "The last line
      *> number on which the report heading report group can be
      *> presented is the line number that is obtained by subtracting
      *> 1 from the value of integer-3 of the FIRST DETAIL phrase"
      *> (each cite.py --check OK). Here HEADING 1 and FIRST DETAIL 8,
      *> so the region is lines 1 to 7, and RH1's LINE 4 lies in it.
      *> The page heading's LINE 5 is in its own region (SR8b, 1 to
      *> 7). The page heading, presented after the report heading,
      *> begins on the line after the report heading's final
      *> LINE-COUNTER setting, 5 (§1985:XIII.3.10.7 GR1, cite.py OK,
      *> kb/Work PB7008), so its LINE 5 is the first line it may
      *> take. The 2002 and later limit, the line before the page
      *> heading's first line (§2023:13.18.57.4 GR8b), would be 4,
      *> which RH1's LINE 4 also meets. The test proves translation
      *> only: no report is generated, so the output is empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5981A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5981a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 HEADING 1 FIRST DETAIL 8.
       01  RH1 TYPE REPORT HEADING.
           05  LINE 4.
               10  COLUMN 1 PIC X VALUE "R".
       01  PH1 TYPE PAGE HEADING.
           05  LINE 5.
               10  COLUMN 1 PIC X VALUE "P".
       01  D1 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5981A.
      *>--- test
      *> id: 1985-SR-XIII_3_8_3-9
      *> rules: [1985-SR-XIII.3.8.3-9]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.8.3 SR9 (THE PAGE CLAUSE). A refusal: the rule
      *> forbids line 35 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2199 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPAGE.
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
           PAGE LIMIT IS 10 LINES.
       01  DET TYPE IS DETAIL.
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L01".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L02".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L03".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L04".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L05".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L06".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L07".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L08".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L09".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L10".
           02 LINE PLUS 1.
              03 COLUMN 1 PIC X(3) VALUE "L11".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
