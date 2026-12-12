      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5782_numeric_control_signed_zero
      *> rules: [GR-13.18.16.4-3]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5782 - a numeric CONTROL item is compared as two numeric operands. §1985:XIII.3.7.4 GR3 (cite.py: OK):
      *> "If the control data item is a numeric data item, the relation test is for the comparison of two numeric operands";
      *> §2023:8.8.4.2.4 (cite.py: OK): "Zero is considered a unique value regardless of the sign; an operand having the
      *> value zero is equal to any other operand having the value zero, whether either operand is positive, negative, or
      *> unsigned"; §2023:13.18.16.4 GR3 (cite.py: OK): a break is tested against a prior control "having the same data
      *> description as the corresponding data item".
      *> DERIVATION. K1 is a zoned item with a separate sign and K2 a packed one, each holding +0 at the first GENERATE (the
      *> save). Between the first and second GENERATE K1 becomes -0 ("-0") and K2 becomes -0 (the one byte 0D, FUNCTION CHAR(14)): each equals zero
      *> (the IF lines show it), so the second GENERATE breaks nothing. Then K2 becomes 1: that is a change, the break is at
      *> K2 and CFK2 prints once during that GENERATE. TERMINATE prints CFK2 then CFK1.
      *>   expected: ZERO1 ZERO2 / CFK2 (the change to 1) / CFK2 / CFK1 (TERMINATE).
      *> Each leg can fail: an image compare of -0 against +0 prints CFK2 and CFK1 before the K2 change; a compare that never
      *> breaks omits the CFK2 of the change.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5782T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5782T.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  G1.
           05  K1    PIC S9 SIGN LEADING SEPARATE VALUE +0.
           05  K1-X  REDEFINES K1 PIC XX.
       01  G2.
           05  K2    PIC S9 COMP-3 VALUE 0.
           05  K2-X  REDEFINES K2 PIC X.
       REPORT SECTION.
       RD  RPT CONTROLS ARE K1 K2.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DTL".
       01  CFK2 TYPE IS CONTROL FOOTING K2 LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "CFK2".
       01  CFK1 TYPE IS CONTROL FOOTING K1 LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "CFK1".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-K2 SECTION.
           USE BEFORE REPORTING CFK2.
       U-K2-P.
           DISPLAY "CFK2".
       U-K1 SECTION.
           USE BEFORE REPORTING CFK1.
       U-K1-P.
           DISPLAY "CFK1".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DTL.
           MOVE "-0" TO K1-X.
           MOVE FUNCTION CHAR(14) TO K2-X.
           IF K1 = 0 DISPLAY "ZERO1".
           IF K2 = 0 DISPLAY "ZERO2".
           GENERATE DTL.
           MOVE 1 TO K2.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB5782T.
      *>--- test
      *> id: pb1234-report-control-float-85
      *> rules: [GR-13.18.16.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1234 - a floating-point CONTROL operand needs a
      *> floating-point data item, and USAGE FLOAT-LONG (like the rest
      *> of the float trio) is a COBOL-2002 introduction, refused at 85
      *> by its introduction gate (COBOL0900). The positive twin is
      *> conformance:cases/13.18.16-CONTROL/pb1234_report_control_float.
      *> "For each data-name-1 an internal data item, known as a prior
      *> control, is implicitly defined, having the same data
      *> description as the corresponding data item"
      *>   cite.py: OK  §2023:13.18.16.4 GR3  (General rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1234R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1234r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CN      USAGE FLOAT-LONG VALUE 1.
       01  WS-K    PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL CN.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE WS-K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb1234_report_control_float
      *> rules: [GR-13.18.16.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1234 - a floating-point CONTROL operand. The report
      *> engine saves each control item's prior value as a string key,
      *> and a floating-point item had no restore arm, so the program
      *> compiled and then died at activation with a run-time
      *> "not implemented" for conforming source.
      *>
      *> No syntax rule of §2023:13.18.16.3 excludes a floating-point
      *> data-name-1.
      *> "For each data-name-1 an internal data item, known as a prior
      *> control, is implicitly defined, having the same data
      *> description as the corresponding data item"
      *>   cite.py: OK  §2023:13.18.16.4 GR3  (General rules)
      *> "the control data items are restored from the prior controls
      *> to their new current values"
      *>   cite.py: OK  §2023:13.18.16.4 GR4a  (General rules)
      *> GR4 a) stores the prior values into the control items while
      *> the control footings print, then restores the new current
      *> values - a same-usage copy each way, so the restored value is
      *> exactly the one the program held.
      *>
      *> DERIVATION. CN (FLOAT-LONG) is the minor control, CS
      *> (FLOAT-SHORT) the major one.
      *> G1: CN = 1, CS = 7 - first GENERATE, no break; DET "05".
      *> G2: unchanged; DET "05".
      *> G3: CN = 1 / 3 (a value binary64 cannot hold exactly): a
      *>     break on CN. CF-N prints with CN's PRIOR value 1 and the
      *>     sum of the two WS-K addends: "CN=1.00 S=010"; then DET.
      *>     After the GENERATE, CN holds exactly its new value again:
      *>     "CN EXACT" (the value is compared with the same quotient
      *>     computed into WS-T).
      *> G4: CS = 8 (a float-short change): a MAJOR break, so CF-N
      *>     prints first (CN = 1/3, "CN=0.33 S=005") and then CF-S
      *>     ("CS=7 S=015"); then DET. CS is 8 again afterwards.
      *> TERMINATE: CF-N "CN=0.33 S=005", CF-S "CS=8 S=005".
      *> Only non-blank lines are displayed, with their line number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1234F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1234f.txt".
           SELECT CHK ASSIGN TO "pb1234f.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  CN      USAGE FLOAT-LONG VALUE 1.
       01  CS      USAGE FLOAT-SHORT VALUE 7.
       01  WS-T    USAGE FLOAT-LONG VALUE 0.
       01  WS-K    PIC 99 VALUE 5.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL CS CN.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE WS-K.
       01  CF-N TYPE CF CN LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CN=".
           03  COLUMN 4 PIC 9.99 SOURCE CN.
           03  COLUMN 9 PIC X(2) VALUE "S=".
           03  COLUMN 11 PIC 999 SUM WS-K.
       01  CF-S TYPE CF CS LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CS=".
           03  COLUMN 4 PIC 9 SOURCE CS.
           03  COLUMN 9 PIC X(2) VALUE "S=".
           03  COLUMN 11 PIC 999 SUM WS-K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           GENERATE DE-1.
           COMPUTE CN = 1 / 3.
           COMPUTE WS-T = 1 / 3.
           GENERATE DE-1.
           IF CN = WS-T
               DISPLAY "CN EXACT"
           ELSE
               DISPLAY "CN CHANGED"
           END-IF.
           MOVE 8 TO CS.
           GENERATE DE-1.
           IF CS = 8
               DISPLAY "CS EXACT"
           ELSE
               DISPLAY "CS CHANGED"
           END-IF.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:13) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1234F.
      *>--- test
      *> id: pb5128_footing_page_groups_control_values
      *> rules: [GR-13.18.16.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> COBOL-85 is not an edition of this program: its page heading and page footing USE procedure references the control data-name
      *> WS-KEY, and "In page heading and page footing report groups, SOURCE clauses and USE statements must not
      *> reference control data-names" (§1985:XIII.3.20.3 SR5; refused COBOL6825 at 85 since kb/Work PB5424).
      *> kb/Work PB5128 - which control values the page footing and page heading USE procedures see when a control
      *> footing's page advance reaches them.
      *>
      *> §1985:XIII.3.20.4 GR13 (cite.py --check): a. "During control break processing of a control footing report
      *> group, any references to control data items in a USE procedure or SOURCE clause associated with that control
      *> footing report group are supplied with prior values." c. "All other data item references within report
      *> groups and their USE procedures access the current values that are contained within the data items at the
      *> time the report group is processed."  So at COBOL-85 the page footing and page heading of the advance see
      *> the CURRENT values (B and 3).  §2023:13.18.16.4 GR4a (and the 2002 text, 13.16.15.3 GR4 a): "If the
      *> printing of the control footing causes a page advance and the page heading or page footing refers to a
      *> control data item, the value produced is similarly the prior value" (A and 2).
      *>
      *> Derivation. PAGE LIMIT 12, LAST DETAIL 9, FOOTING 9.  Page 1: PH on line 1, CH-MAJ line 2, CH-MIN line 3,
      *> DE lines 4 and 5.  GENERATE 3 (minor break, WS-MIN 2) prints CF-MIN (6), CH-MIN (7), DE (8).  GENERATE 4
      *> breaks WS-MAJ: CF-MIN prints at line 9 and CF-MAJ does not fit above LAST DETAIL 9, so the page advances:
      *> page footing, then page heading.  Their USE procedures run with prior (2002 and later) A 2 or current (85)
      *> B 3.  CH-MAJ and CH-MIN of the new page are current at every edition (B 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5128PGVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENBRK.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS BRK-RPT.
       WORKING-STORAGE SECTION.
       01  WS-MAJ    PIC X VALUE SPACE.
       01  WS-MIN    PIC 9 VALUE 0.
       01  WS-QUIET  PIC X VALUE "N".
       REPORT SECTION.
       RD  BRK-RPT CONTROLS ARE WS-MAJ WS-MIN
           PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 9 FOOTING 9.
       01  PH-GRP TYPE PAGE HEADING LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  CH-MAJ TYPE CONTROL HEADING WS-MAJ LINE PLUS 1.
           02  COLUMN 1 PIC X(6) VALUE "CH-MAJ".
       01  CH-MIN TYPE CONTROL HEADING WS-MIN LINE PLUS 1.
           02  COLUMN 1 PIC X(6) VALUE "CH-MIN".
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-MIN TYPE CONTROL FOOTING WS-MIN LINE PLUS 1.
           02  COLUMN 1 PIC X(6) VALUE "CF-MIN".
       01  CF-MAJ TYPE CONTROL FOOTING WS-MAJ LINE PLUS 1.
           02  COLUMN 1 PIC X(6) VALUE "CF-MAJ".
       01  PF-GRP TYPE PAGE FOOTING LINE 11.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH-GRP.
       U-PH-1.
           IF WS-QUIET = "N"
               DISPLAY "PH " WS-MAJ " " WS-MIN.
       U-CH-MAJ SECTION.
           USE BEFORE REPORTING CH-MAJ.
       U-CH-MAJ-1.
           IF WS-QUIET = "N"
               DISPLAY "CH-MAJ " WS-MAJ " " WS-MIN.
       U-CH-MIN SECTION.
           USE BEFORE REPORTING CH-MIN.
       U-CH-MIN-1.
           IF WS-QUIET = "N"
               DISPLAY "CH-MIN " WS-MAJ " " WS-MIN.
       U-DE SECTION.
           USE BEFORE REPORTING DE-GRP.
       U-DE-1.
           IF WS-QUIET = "N"
               DISPLAY "DE " WS-MAJ " " WS-MIN.
       U-CF-MIN SECTION.
           USE BEFORE REPORTING CF-MIN.
       U-CF-MIN-1.
           IF WS-QUIET = "N"
               DISPLAY "CF-MIN " WS-MAJ " " WS-MIN.
       U-CF-MAJ SECTION.
           USE BEFORE REPORTING CF-MAJ.
       U-CF-MAJ-1.
           IF WS-QUIET = "N"
               DISPLAY "CF-MAJ " WS-MAJ " " WS-MIN.
       U-PF SECTION.
           USE BEFORE REPORTING PF-GRP.
       U-PF-1.
           IF WS-QUIET = "N"
               DISPLAY "PF " WS-MAJ " " WS-MIN.
       END DECLARATIVES.
       MAIN-PROC SECTION.
       MAIN-1.
           OPEN OUTPUT RPT-FILE.
           INITIATE BRK-RPT.
           DISPLAY "GENERATE 1".
           MOVE "A" TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DE-GRP.
           DISPLAY "GENERATE 2".
           GENERATE DE-GRP.
           DISPLAY "GENERATE 3".
           MOVE 2 TO WS-MIN.
           GENERATE DE-GRP.
           DISPLAY "GENERATE 4".
           MOVE "B" TO WS-MAJ.
           MOVE 3 TO WS-MIN.
           GENERATE DE-GRP.
           MOVE "Y" TO WS-QUIET.
           TERMINATE BRK-RPT.
           CLOSE RPT-FILE.
           GOBACK.
       END PROGRAM PB5128PGVAL.
      *>--- test
      *> id: pb1187_terminate_restore_last_85
      *> rules: [GR-13.18.16.4-5, GR-14.9.46.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> (The id keeps its _85 suffix. The page footing is COBOL-2002's: it starts on a relative line, which 1985:XIII.3.15.3 SR9
      *> forbids, and SOURCEs the control items, which 1985:XIII.3.20.3 SR5 forbids; kb/Work PB5079.)
      *> kb/Work PB1187 - TERMINATE restores the control data items
      *> LAST: the final page footing and the report footing are
      *> composed while the control items still hold their PRIOR values.
      *>
      *> "a) The contents of any control data items are changed to
      *> their prior values."            (TERMINATE GR3, the bracket)
      *> "c) The report footing is printed, if defined."
      *>   cite.py: OK  §2023:14.9.46.4 GR3c  (General rules)
      *> "d) The contents of any control data items are restored to the
      *> values they had at the start of execution of the TERMINATE
      *> statement."
      *>   cite.py: OK  §2023:14.9.46.4 GR3d  (General rules)
      *> "If a report footing is defined and is not on a page by itself,
      *> the page footing on the last page is immediately followed by
      *> the report footing."
      *>   cite.py: OK  §2023:13.18.57.4 GR6f.2  (General rules)
      *> "When a TERMINATE statement is executed, if any control footing
      *> is defined for the report, the prior controls are stored in the
      *> control data items before each control footing is printed"
      *>   cite.py: OK  §2023:13.18.16.4 GR5  (General rules)
      *>
      *> DERIVATION. The one GENERATE runs with WS-A = 1, WS-B = 1, so
      *> both prior controls hold 1. The program then moves 3 and 4 into
      *> the control items and executes TERMINATE: a) puts 1 and 1 back,
      *> b) prints CF WS-B then CF WS-A (1 1), the last page's page
      *> footing prints (FOOTING 18 + 1 = line 19) and c) the report
      *> footing follows it (LINE-COUNTER 19 + 1 = line 20) - all four
      *> BEFORE d), so under the 2002 and later text all four show 1 1.
      *> d) then restores 3 and 4, which the DISPLAY after TERMINATE shows.
      *> (At COBOL-85 the page footing would see the CURRENT values,
      *> §1985:XIII.3.20.4 GR13c, kb/Work PB5128; this program's page
      *> footing is illegal there, so
      *> pb5128_terminate_page_footing_control_values carries that edge.)
      *> Fails if d) runs before the page footing / report footing (the
      *> defect: "PF 3 4" / "RF 3 4"), or never runs ("AFTER 1 1").
      *> Placement: FIRST DETAIL 2 (the first body group on the page,
      *> §2023:13.18.35.4 GR5b.3), then LINE PLUS 1 per group.
      *> Only non-blank lines are displayed, with their line number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1187T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1187t.txt".
           SELECT CHK ASSIGN TO "pb1187t.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 9     VALUE 1.
       01  WS-B    PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-A WS-B
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE".
           02  COLUMN 5 PIC 9 SOURCE WS-A.
           02  COLUMN 7 PIC 9 SOURCE WS-B.
       01  TYPE CF WS-B LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFB".
           02  COLUMN 5 PIC 9 SOURCE WS-A.
           02  COLUMN 7 PIC 9 SOURCE WS-B.
       01  TYPE CF WS-A LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFA".
           02  COLUMN 5 PIC 9 SOURCE WS-A.
           02  COLUMN 7 PIC 9 SOURCE WS-B.
       01  TYPE PF LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "PF".
           02  COLUMN 5 PIC 9 SOURCE WS-A.
           02  COLUMN 7 PIC 9 SOURCE WS-B.
       01  TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF".
           02  COLUMN 5 PIC 9 SOURCE WS-A.
           02  COLUMN 7 PIC 9 SOURCE WS-B.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE 3 TO WS-A.
           MOVE 4 TO WS-B.
           TERMINATE R-1.
           DISPLAY "AFTER " WS-A " " WS-B.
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
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:7) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1187T.
      *>--- test
      *> id: pb5128_terminate_footing_control_values
      *> rules: [GR-13.18.16.4-5, GR-14.9.46.4-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5128, PB5424 - the control footing and report footing half of
      *> pb5128_terminate_page_footing_control_values, legal at every edition: its page footing USE procedure is
      *> left out, because at COBOL-85 a page footing USE statement must not reference a control data-name
      *> (§1985:XIII.3.20.3 SR5). §1985:XIII.3.20.4 GR13 b (cite.py --check): "When a TERMINATE statement is executed,
      *> the report writer control system makes the prior control data item values available to SOURCE clause or USE
      *> procedure references in control footing and report footing report groups as though a control break had been
      *> detected in the highest control data-name."
      *>
      *> Derivation. WS-KEY 1, GENERATE; WS-KEY 2, GENERATE: a break, CF-K prints under the prior 1 ("CF-K 1").
      *> WS-KEY 3, TERMINATE: CF-K under the prior 2 ("CF-K 2"), the report footing under the prior 2 ("RF 2"), at
      *> every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5128TCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5128C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS TRM-RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY    PIC 9 VALUE 0.
       01  WS-KEY-E PIC X.
       REPORT SECTION.
       RD  TRM-RPT CONTROLS ARE WS-KEY
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  PH-GRP TYPE PAGE HEADING LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-K TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CF-K".
       01  PF-GRP TYPE PAGE FOOTING LINE 19.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF-GRP TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-CF SECTION.
           USE BEFORE REPORTING CF-K.
       U-CF-1.
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "CF-K " WS-KEY-E.
       U-RF SECTION.
           USE BEFORE REPORTING RF-GRP.
       U-RF-1.
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "RF " WS-KEY-E.
       END DECLARATIVES.
       MAIN-PROC SECTION.
       MAIN-1.
           OPEN OUTPUT RPT-FILE.
           INITIATE TRM-RPT.
           MOVE 1 TO WS-KEY.
           GENERATE DE-GRP.
           MOVE 2 TO WS-KEY.
           GENERATE DE-GRP.
           MOVE 3 TO WS-KEY.
           TERMINATE TRM-RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5128TCF.
      *>--- test
      *> id: pb5128_terminate_page_footing_control_values
      *> rules: [GR-13.18.16.4-5, GR-14.9.46.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> COBOL-85 is not an edition of this program: its page footing USE procedure references the control data-name
      *> WS-KEY, and "In page heading and page footing report groups, SOURCE clauses and USE statements must not
      *> reference control data-names" (§1985:XIII.3.20.3 SR5; refused COBOL6825 at 85 since kb/Work PB5424).
      *> kb/Work PB5128 - the page footing TERMINATE prints: which control values its USE procedure sees.
      *>
      *> §1985:XIII.3.20.4 GR13 (cite.py --check): b. "When a TERMINATE statement is executed, the report writer
      *> control system makes the prior control data item values available to SOURCE clause or USE procedure
      *> references in control footing and report footing report groups as though a control break had been detected
      *> in the highest control data-name." c. "All other data item references within report groups and their USE
      *> procedures access the current values that are contained within the data items at the time the report group
      *> is processed."  So at COBOL-85 the last page footing sees the CURRENT value of WS-KEY and the control and
      *> report footings the prior one.  §2023:14.9.46.4 GR3 (kb/Work PB1187): the control items are restored to
      *> their current values LAST, after the page footing and the report footing, so from 2002 all three see the
      *> prior value.
      *>
      *> Derivation. WS-KEY 1, GENERATE (first: priors saved, no footing); WS-KEY 2, GENERATE: a break at WS-KEY,
      *> CF-K prints under the prior value 1 ("CF-K 1") and the new current value 2 becomes the prior.  WS-KEY 3,
      *> TERMINATE: CF-K prints under the prior 2 ("CF-K 2") at every edition; the page footing then prints: current
      *> 3 at --std 85 ("PF 3"), prior 2 from 2002 ("PF 2"); the report footing sees the prior 2 ("RF 2") at every
      *> edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5128TERM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5128T.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS TRM-RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY    PIC 9 VALUE 0.
       REPORT SECTION.
       RD  TRM-RPT CONTROLS ARE WS-KEY
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  PH-GRP TYPE PAGE HEADING LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  DE-GRP TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-K TYPE CONTROL FOOTING WS-KEY LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CF-K".
       01  PF-GRP TYPE PAGE FOOTING LINE 19.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF-GRP TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-CF SECTION.
           USE BEFORE REPORTING CF-K.
       U-CF-1.
           DISPLAY "CF-K " WS-KEY.
       U-PF SECTION.
           USE BEFORE REPORTING PF-GRP.
       U-PF-1.
           DISPLAY "PF " WS-KEY.
       U-RF SECTION.
           USE BEFORE REPORTING RF-GRP.
       U-RF-1.
           DISPLAY "RF " WS-KEY.
       END DECLARATIVES.
       MAIN-PROC SECTION.
       MAIN-1.
           OPEN OUTPUT RPT-FILE.
           INITIATE TRM-RPT.
           MOVE 1 TO WS-KEY.
           GENERATE DE-GRP.
           MOVE 2 TO WS-KEY.
           GENERATE DE-GRP.
           MOVE 3 TO WS-KEY.
           TERMINATE TRM-RPT.
           CLOSE RPT-FILE.
           GOBACK.
       END PROGRAM PB5128TERM.
      *>--- test
      *> id: pb5775-control-homonym
      *> rules: [SR-13.18.16.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5775 (batch-9 code reads). §2023:8.4.2.2.3 SR1 (cite.py: OK):
      *> "uniqueness shall be established through a sequence of qualifiers
      *> that precludes any ambiguity of reference".
      *> W-KEY is a Working-Storage item and a Report Section sum counter
      *> of RD RPT, and CONTROL IS W-KEY names it unqualified: refused as a
      *> nonunique reference (W-KEY OF WS-A is the qualified, legal form).
      *> MEASURED BEFORE kb/Work PB5775: accepted, binding to Working-Storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLHOM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "CTLHOM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A.
           02  W-KEY       PIC X  VALUE "P".
           02  W-AMT       PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT CONTROL IS W-KEY.
       01  DE-G TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE W-AMT.
       01  CF-W TYPE CONTROL FOOTING W-KEY LINE PLUS 1.
           02  W-KEY COLUMN 5 PIC 99 SUM W-AMT.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-F.
           INITIATE RPT.
           MOVE 1 TO W-AMT.
           GENERATE DE-G.
           TERMINATE RPT.
           CLOSE RPT-F.
           DISPLAY "COMPILED AND RAN".
           STOP RUN.
      *>--- test
      *> id: pb5573_control_name_ref_mod_2002
      *> rules: [SR-13.18.16.3-4, SR-13.18.57.3-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5573. A reference-modified control name is a 2002 introduction.
      *> "Data-name-1 may be reference modified"
      *>   cite.py: OK  §2023:13.18.16.3 SR4 (ISO/IEC 1989:2002 13.16.15.2 SR4)
      *> "Data-name-1 and data-name-2 may be qualified and reference modified"
      *>   cite.py: OK  §2002:13.16.55.2 SR10 (§2023:13.18.57.3 SR10)
      *> so CONTROL IS WK (1:1), TYPE CH WK (1:1) and TYPE CF WK (1:1) compile
      *> from 2002 (at 85 each is refused COBOL0900: the refusal tests
      *> pb5573-control-clause-ref-mod-85 and pb5573-type-control-ref-mod-85).
      *> DERIVATION. The control data item is WK (1:1), the first character
      *> of WK only.
      *> G1 (WK = "AB"): the first GENERATE presents the control heading,
      *>   "CH=A", then the detail "AB".
      *> G2 (WK = "AC"): WK (1:1) is still "A": no control break, the detail
      *>   "AC" alone. Fails here if the whole of WK is taken as the control.
      *> G3 (WK = "BC"): a control break. The control footing presents with
      *>   the prior control value, "CF=A", then the control heading "CH=B"
      *>   and the detail "BC".
      *> TERMINATE: the control footing "CF=B".
      *> Each non-blank line of the report is displayed in brackets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5573RM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5573rm.txt".
           SELECT CHK ASSIGN TO "pb5573rm.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WK      PIC X(2) VALUE "AB".
       01  WS-EOF  PIC X    VALUE "N".
       01  WS-I    PIC 99   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS WK (1:1).
       01  CH-1 TYPE CH WK (1:1) LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CH=".
           03  COLUMN 4 PIC X SOURCE WK (1:1).
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE WK.
       01  CF-1 TYPE CF WK (1:1) LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CF=".
           03  COLUMN 4 PIC X SOURCE WK (1:1).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE "AC" TO WK.
           GENERATE DE-1.
           MOVE "BC" TO WK.
           GENERATE DE-1.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE (1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5573RM.
      *>--- test
      *> id: pb177-control-occurs-depending
      *> rules: [SR-13.18.16.3-5]
      *> portable: unverified
      *>---
      *> ISO 13.18.16.3 SR5: "The entry specified by data-name-1 shall not have an occurs-depending table
      *> subordinate to it." Unscreened until kb/Work PB177 arm C - measured: it compiled and ran silently.
      *> NOTE THE PREMISE CHECK (feedback_validate_the_premise_not_only_the_rule): CG is NOT a variable-length
      *> group, so SR7 does not reach it - 8.5.1.12.1 defines that term over dynamic-length elementary items
      *> and dynamic-CAPACITY tables, and an occurs-DEPENDING table is neither. SR5 exists precisely because
      *> SR7 does not cover this shape; a screen written for only one of them leaves the other open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb177n4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 NN PIC 9 VALUE 2.
       01 CG.
          05 CT OCCURS 1 TO 5 DEPENDING ON NN PIC X(3).
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           CONTROL IS CG
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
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
      *> id: pb205-control-operand-not-unique
      *> rules: [SR-13.18.16.3-6]
      *> portable: unverified
      *>---
      *> ISO 13.18.16.3 SR6: "Data-name-1 shall be unique in any given CONTROL
      *> clause." Uniqueness is of the WRITTEN reference - SR6's own second
      *> sentence permits two operands to "refer to the same physical data item
      *> or to overlapping data items", so the referenced item cannot be what
      *> distinguishes them, and 13.18.57.3 SR10 could not name a level
      *> unambiguously if it were. CX(1:3) CX(4:3) in the SAME clause is legal
      *> for that reason and is the positive witness (2023/pb205_control_ref_mod);
      *> the same reference twice is not.
      *> MEASURED BEFORE kb/Work PB205: accepted, building two control levels
      *> over one item, so every break at the major level also broke the minor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROLS ARE CX CX.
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
      *> id: pb5078-controls-one-item-twice
      *> rules: [SR-13.18.16.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5078 - 1985:XIII.3.7.3 SR2: "Each recurrence of data-name-1 must identify a different data item." (cite.py: OK).
      *> WS-A and WS-A OF WS-G are two spellings of ONE item, so the COBOL-85 CONTROL clause names it twice. COBOL-2002 and later ask
      *> the written reference instead (2023:13.18.16.3 SR6: the two operands may refer to the same item), so this compiles there.
      *> conformance:pb5078-controls-one-item-twice-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5078AN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5078AN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-A PIC X.
       REPORT SECTION.
       RD  RPT CONTROLS ARE WS-A WS-A OF WS-G.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
