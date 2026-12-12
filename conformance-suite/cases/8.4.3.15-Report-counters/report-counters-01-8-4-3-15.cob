      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb957_next_group_forms
      *> rules: [GR-8.4.3.15.4-2, GR-8.4.3.15.4-4, SR-13.18.35.3-1, GR-13.18.35.4-4, SR-13.18.37.3-2, GR-13.18.37.4-2, GR-13.18.37.4-3, GR-13.18.37.4-4, GR-13.18.37.4-5, GR-13.18.37.4-6, GR-14.9.16.4-6, FMT-13.18.37.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> THE NEXT GROUP CLAUSE, EVERY FORM A BODY GROUP, A REPORT HEADING AND A PAGE FOOTING CAN WRITE
      *> (kb/Work PB957 — the clause was refused by name, COBOL0899, at every edition; kb/Work PB951 —
      *> `+` was a bare parse error where the standard makes it the word PLUS's synonym).
      *>
      *> THE RULES.
      *> §2023:13.18.37.3 SR2 / §2023:13.18.35.3 SR1 / §2023:13.18.14.3 SR2 — "PLUS and + are synonyms." DE-A writes
      *>   NEXT GROUP PLUS 2 and DE-B writes NEXT GROUP + 2 (and LINE + 1 beside LINE PLUS 1); each pair
      *>   must place identically. (The relative COLUMN form is a 2002 addition, so the COLUMN spelling pair
      *>   is pinned by pb951_relative_sign_synonyms at 2002.)
      *> §2023:13.18.37.4 GR2 — the clause "modifies the value of the current report's LINE-COUNTER after the
      *>   printing of the last line" of its group.
      *> GR3 b) (report heading, relative) — "integer-2 is added to LINE-COUNTER".
      *> GR4 a) (body group, absolute) — if LINE-COUNTER is less than integer-1 it is set to integer-1;
      *>   otherwise integer-1 goes to a save location, LINE-COUNTER is set to the FOOTING integer, a page
      *>   advance takes place before the next non-dummy body group, and GR4 a) 3. places a next group of
      *>   relative lines "on the next line following the line number in the save location".
      *> GR4 b) (body, relative) — integer-2 is added when the sum is less than FOOTING.
      *> GR4 c) (body, NEXT PAGE) — "the FOOTING integer is moved to LINE-COUNTER".
      *> GR5 b) (page footing, relative) — integer-2 is added to LINE-COUNTER, which moves a report footing
      *>   placed relative to it (§2023:13.18.35.4 GR5b 5.: LINE-COUNTER + integer-2 after a page footing).
      *> GR6 — WITH RESET: PAGE-COUNTER is set to 1 at the next page advance (§2023:14.9.16.4 GR6d).
      *>
      *> THE PAGE: PAGE LIMIT 20, HEADING 1, FIRST DETAIL 5, LAST DETAIL 14, FOOTING 16 (§2023:13.18.39).
      *> DERIVATION, group by group (LC = LINE-COUNTER, PC = PAGE-COUNTER; INITIATE: LC 0, PC 1).
      *>  GENERATE DE-A (the first GENERATE, §2023:14.9.16.4 GR4):
      *>   RH    LINE 1 absolute -> line 1 "RH". GR3 b): LC 1 + 1 = 2.
      *>   PH    relative, a report heading on this page -> LC + 1 = 3 (§2023:13.18.35.4 GR5b.2): "PH 1".
      *>         (Without the RH's NEXT GROUP it would print on line 2.)
      *>   DE-A  first body group on the page -> FIRST DETAIL 5 (GR5 b) 3.): "A05". GR4 b): 5 + 2 = 7.
      *>  GENERATE DE-B: page fit 7 + 1 = 8 <= 14 -> line 8 "B08". GR4 b) (+): 8 + 2 = 10.
      *>  GENERATE DE-C: 10 + 1 = 11 -> line 11 "C11". GR4 a): 11 < 12, so LC = 12.
      *>  GENERATE DE-A: 12 + 1 = 13 -> line 13 "A13". GR4 b): 13 + 2 = 15 < 16, so LC = 15.
      *>  GENERATE DE-D: page fit 15 + 1 = 16 > 14 FAILS -> page advance (§2023:14.9.16.4 GR6):
      *>   PF    FOOTING + 1 = 17 "PF 1"; GR5 b): LC 17 + 1 = 18. Form feed, PC 2, LC 0.
      *>   PH    no report heading on this page -> HEADING + 1 - 1 = 1: "PH 2".
      *>   DE-D  FIRST DETAIL 5 "D05". GR4 c): LC = FOOTING 16; GR6: the next advance resets PC.
      *>  GENERATE DE-A: 16 + 1 = 17 > 14 -> advance: PF line 17 "PF 2"; form feed; PC = 1 (GR6, NOT 3);
      *>   PH line 1 "PH 1"; DE-A at FIRST DETAIL 5 "A05"; LC 5 + 2 = 7.
      *>  GENERATE DE-E: 7 + 1 = 8 -> line 8 "E08". GR4 a): LC 8 is NOT less than 6, so 6 goes to the
      *>   save location and LC = FOOTING 16.
      *>  GENERATE DE-B: GR4 a) — the page advance: PF line 17 "PF 1"; form feed; PC 2; PH line 1 "PH 2".
      *>   DE-B has only relative lines, so GR4 a) 3.: its first line is 6 + 1 = 7 (NOT FIRST DETAIL 5):
      *>   "B07". GR4 b): LC 9.
      *>  TERMINATE (§2023:14.9.46.4 GR3; no CONTROL clause): PF line 17 "PF 2"; §2023:13.18.37.4 GR5b LC 18; RF, a page
      *>   footing printed on this page -> LC + 1 = 19 "RF" (without the PF's NEXT GROUP, line 18).
      *>
      *> THE READ-BACK numbers every physical line of each page (the PB484 byte reader) and shows each form
      *> feed as a PAGE marker, so every blank line the clause produced is visible.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NGF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb957ngf.txt".
           SELECT CHK ASSIGN TO "pb957ngf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-NG.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-NG PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5
                LAST DETAIL 14 FOOTING 16.
       01  RH-G TYPE RH NEXT GROUP PLUS 1.
           02  LINE 1.
               03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH-G TYPE PH.
           02  LINE + 1.
               03  COLUMN 1 PIC X(2) VALUE "PH".
               03  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-A TYPE DE NEXT GROUP PLUS 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  DE-B TYPE DE NEXT GROUP + 2.
           02  LINE + 1.
               03  COLUMN 1 PIC X VALUE "B".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  DE-C TYPE DE NEXT GROUP IS 12.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "C".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  DE-D TYPE DE NEXT GROUP NEXT PAGE WITH RESET.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "D".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  DE-E TYPE DE NEXT GROUP 6.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "E".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  PF-G TYPE PF NEXT GROUP + 1.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "PF".
               03  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  RF-G TYPE RF.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-NG.
           GENERATE DE-A.
           GENERATE DE-B.
           GENERATE DE-C.
           GENERATE DE-A.
           GENERATE DE-D.
           GENERATE DE-A.
           GENERATE DE-E.
           GENERATE DE-B.
           TERMINATE R-NG.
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
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB957NGF.
      *>--- test
      *> id: pb1247_line_placement_unpaged_85
      *> rules: [GR-8.4.3.15.4-4, GR-13.18.35.4-1, GR-13.18.35.4-3, GR-13.18.35.4-5, GR-13.18.35.4-7]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1247 - run-time line placement: a relative line with an
      *> integer-2 of zero OVERWRITES the preceding line, and a report
      *> NOT divided into pages places its report heading and report
      *> footing at LINE-COUNTER + integer-2.
      *>
      *> "Each report group shall be described such that, when it is
      *> printed, no lines or groups of lines overlap each other, except
      *> that the non-space characters of a relative line specified with
      *> an integer-2 of zero will overwrite the corresponding characters
      *> of the preceding line."
      *>   cite.py: OK  §2023:13.18.35.4 GR3  (General rules)
      *> "If the first LINE NUMBER clause of the report group is relative
      *> and the report is not divided into pages, the report group's
      *> first line number is obtained by adding integer-2 to the current
      *> value of the report's LINE-COUNTER."
      *>   cite.py: OK  §2023:13.18.35.4 GR5 5. c)  (General rules)
      *> "The report's LINE-COUNTER identifier contains the line number
      *> within the page of the most recent line to have been printed."
      *>   cite.py: OK  §2023:13.18.35.4 GR1  (General rules)
      *>
      *> DERIVATION (RD with no PAGE clause - one page of indefinite
      *> length; LINE-COUNTER 0 after INITIATE):
      *>   RH LINE PLUS 3              -> 0 + 3 = line 3  "RHEAD"
      *>   DET (x2): LINE PLUS 1 "ABC" in column 1, then LINE PLUS 0
      *>     "XYZ" in column 5 - the same line, the two merged:
      *>                               -> lines 4 and 5  "ABC XYZ"
      *>   RF LINE PLUS 2              -> 5 + 2 = line 7  "RFOOT"
      *>   Lines 1, 2 and 6 are blank. LINE-COUNTER after the first
      *>   GENERATE is 4 (the line the LINE PLUS 0 overwrote).
      *> Fails if the zero advance is forced to one line ("    XYZ" on a
      *> line of its own, and every later line one lower), or if the
      *> unpaged RH / RF take the paged formulas (the defect: RHEAD on
      *> line 2, HEADING + integer-2 - 1; RFOOT pushed below the body).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1247L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1247l.txt".
           SELECT CHK ASSIGN TO "pb1247l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1.
       01  RH-1 TYPE RH LINE PLUS 3.
           02  COLUMN 1 PIC X(5) VALUE "RHEAD".
       01  DET-1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "ABC".
           02  LINE PLUS 0.
               03  COLUMN 5 PIC X(3) VALUE "XYZ".
       01  RF-1 TYPE RF LINE PLUS 2.
           02  COLUMN 1 PIC X(5) VALUE "RFOOT".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DET-1.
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
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           MOVE WS-LN TO WS-LN-E
           DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:7) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1247L.
      *>--- test
      *> id: l1m8_counters_dummy_suppressed
      *> rules: [GR-8.4.3.15.4-5]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:8.4.3.15.4 GR5 — PAGE-COUNTER/LINE-COUNTER unaffected by a
      *> dummy report group and by a SUPPRESSed report group
      *> GR5: "The values of PAGE-COUNTER and LINE-COUNTER are not
      *>   affected by the processing of a dummy report group, nor by the
      *>   processing of a report group whose printing is suppressed by
      *>   means of the SUPPRESS statement."
      *>   cite.py: OK  §2023:8.4.3.15.4 GR5  (General rules)
      *> DUMMY. The standard uses the term (8.4.3.15.4 5); 13.18.37.4
      *>   4) a) "just before any other non-dummy body group is printed"
      *>   -> OK §2023:13.18.37.4 GR4a) without a glossary entry. A body group
      *>   with no LINE clause is one: "Each report group is divided
      *>   vertically into zero, one, or more lines" (OK §2023:13.8.6.2.2),
      *>   "the set of report lines, if any" (OK §2023:13.18.35.3 SR6), and
      *>   "Each LINE clause in a given report group description defines
      *>   a report line" (OK §2023:13.18.35.4 GR1). DUM below has no LINE
      *>   clause and one unprintable SOURCE item, so it has zero lines.
      *> SUPPRESS. The declarative runs "Before any page fit processing"
      *>   (OK §2023:14.9.49.4 GR9c); SUPPRESS then inhibits "Any page
      *>   advance associated with the report group" (OK §2023:14.9.45.4 GR3
      *>   b)), "The processing of any NEXT GROUP clause" (OK 3) c)) and
      *>   "Any changes to LINE-COUNTER" (OK 3) d)).
      *> Layout rules (all OK under cite.py --check):
      *>   INITIATE: PC 1 (OK §2023:8.4.3.15.4 GR2), LC 0 (OK §2023:8.4.3.15.4 GR3).
      *>   DE lower limit = LAST DETAIL 7 (OK §2023:13.18.57.4 GR8e).
      *>   Relative group fit: trial = LC + 1, success iff <= 7
      *>     (OK §2023:13.18.35.4 GR4); line = FIRST DETAIL 2 if first body
      *>     group on the page (OK §2023:13.18.35.4 GR5b.3), else LC + 1.
      *>   Page advance: PC + 1 (OK §2023:14.9.16.4 GR6d), LC 0 (6) e)).
      *>   NEXT GROUP PLUS 9: LC + 9 if < FOOTING 9, else LC := 9
      *>     (§2023:13.18.37.4 GR4b; cite.py labels it "4) a) 3." - the
      *>     PB1554 labelling slip).
      *> DERIVATION (C = what an unsuppressed / printed group would do):
      *>   S0  after INITIATE                      LC= 0 PC= 1
      *>   S1  DET-A, first body group -> line 2   LC= 2 PC= 1
      *>   S2  DUM                                 LC= 2 PC= 1
      *>   S3  DET-S suppressed (C: line 3, NG+1 -> LC 4)
      *>                                           LC= 2 PC= 1
      *>   S4  DET-A x5 -> lines 3,4,5,6,7         LC= 7 PC= 1
      *>   S5  DUM (C: a printed line would need 8 > 7, advance)
      *>                                           LC= 7 PC= 1
      *>   S6  DET-S suppressed (C: fit 8 > 7 -> page advance)
      *>                                           LC= 7 PC= 1
      *>   S7  DET-A: fit 8 > 7 -> advance, line 2 LC= 2 PC= 2
      *>   S8  DET-N: fit 3 <= 7, line 3; NG 3+9=12 not < 9 -> LC 9
      *>                                           LC= 9 PC= 2
      *>   S9  DUM - the discriminating leg: any page fit run for the
      *>       dummy (trial >= 9 > 7) would advance to PC 3
      *>                                           LC= 9 PC= 2
      *>   S10 DET-S suppressed (C: fit 10 > 7 -> advance)
      *>                                           LC= 9 PC= 2
      *>   S11 DET-A: fit 10 > 7 -> advance, line 2 LC= 2 PC= 3
      *> S2/S5/S9 pin the dummy half; S3/S6/S10 the SUPPRESS half; S7,
      *> S8 and S11 are the printed controls that do move the counters.
      *> Edition: every construct here (TYPE DE, LINE PLUS, NEXT GROUP
      *>   PLUS, the PAGE LIMIT phrases, USE BEFORE REPORTING, SUPPRESS
      *>   PRINTING, LINE-COUNTER/PAGE-COUNTER as senders) is COBOL-85
      *>   Report Writer, so the golden lives in the 85 directory and
      *>   the introducing edition is the one the corpus runner compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "l1m8rc.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-CNT.
       WORKING-STORAGE SECTION.
       01 WS-AMT  PIC 99 VALUE 0.
       01 W-LC    PIC 99.
       01 W-PC    PIC 99.
       01 W-TAG   PIC X(3).
       01 I       PIC 9.
       01  W-LC-E PIC Z9.
       01  W-PC-E PIC Z9.
       REPORT SECTION.
       RD R-CNT
           PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 7 FOOTING 9.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "AMT=".
          02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       01 DET-S TYPE DE LINE PLUS 1 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "SUP".
       01 DET-N TYPE DE LINE PLUS 1 NEXT GROUP PLUS 9.
          02 COLUMN 1 PIC X(3) VALUE "NGR".
       01 DUM TYPE DE.
          02 PIC 99 SOURCE IS WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP-SECTION SECTION.
           USE BEFORE REPORTING DET-S.
       SUP-PARA.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-CNT.
           MOVE "S0" TO W-TAG. PERFORM SHOW.
           MOVE 1 TO WS-AMT. GENERATE DET-A.
           MOVE "S1" TO W-TAG. PERFORM SHOW.
           MOVE 2 TO WS-AMT. GENERATE DUM.
           MOVE "S2" TO W-TAG. PERFORM SHOW.
           GENERATE DET-S.
           MOVE "S3" TO W-TAG. PERFORM SHOW.
           PERFORM VARYING I FROM 3 BY 1 UNTIL I > 7
               MOVE I TO WS-AMT
               GENERATE DET-A
           END-PERFORM.
           MOVE "S4" TO W-TAG. PERFORM SHOW.
           MOVE 8 TO WS-AMT. GENERATE DUM.
           MOVE "S5" TO W-TAG. PERFORM SHOW.
           GENERATE DET-S.
           MOVE "S6" TO W-TAG. PERFORM SHOW.
           MOVE 9 TO WS-AMT. GENERATE DET-A.
           MOVE "S7" TO W-TAG. PERFORM SHOW.
           GENERATE DET-N.
           MOVE "S8" TO W-TAG. PERFORM SHOW.
           MOVE 10 TO WS-AMT. GENERATE DUM.
           MOVE "S9" TO W-TAG. PERFORM SHOW.
           GENERATE DET-S.
           MOVE "S10" TO W-TAG. PERFORM SHOW.
           MOVE 11 TO WS-AMT. GENERATE DET-A.
           MOVE "S11" TO W-TAG. PERFORM SHOW.
           TERMINATE R-CNT.
           CLOSE RPT.
           DISPLAY "END".
           EXIT PROGRAM.
       SHOW.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-LC TO W-LC-E
           MOVE W-PC TO W-PC-E
           DISPLAY W-TAG " LC=" W-LC-E " PC=" W-PC-E.
       END PROGRAM L1M8RC.
