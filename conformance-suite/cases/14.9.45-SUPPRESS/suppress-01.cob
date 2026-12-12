      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1186_suppress_named_group_85
      *> rules: [GR-14.9.45.4-1, GR-14.9.45.4-2]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1186 - SUPPRESS inhibits only the report group its
      *> USE procedure names, and only that group's CURRENT instance.
      *>
      *> "The SUPPRESS statement inhibits printing only for the report
      *> group named in the USE procedure within which the SUPPRESS
      *> statement appears."
      *>   cite.py: OK  §2023:14.9.45.4 GR1  (General rules)
      *> "The effect of the SUPPRESS statement is limited to the current
      *> instance of the report group."
      *>   cite.py: OK  §2023:14.9.45.4 GR2  (General rules)
      *> "Procedure-names within a declarative section may be referenced
      *> in a different declarative section or in a nondeclarative
      *> procedure only with a PERFORM statement."
      *>   cite.py: OK  §2023:14.9.49.3 SR4  (Syntax rules)
      *>
      *> DERIVATION. SUP-B's SUPPRESS names DET-B (its USE procedure).
      *> WS-N counts GENERATEs, so each printed line names its instance.
      *>  1. SUP-B is PERFORMed from the MAIN program with WS-SUP = "Y":
      *>     no instance of DET-B is current, so the SUPPRESS has no
      *>     effect - on anything. GENERATE DET-A (1), DET-B (2) with
      *>     WS-SUP = "N": both print.        -> "A1", "B2"
      *>  2. WS-SUP = "Y". GENERATE DET-A (3): DET-A's own declarative
      *>     PERFORMs SUP-B, whose SUPPRESS names DET-B - not the group
      *>     being produced - so DET-A prints.            -> "A3"
      *>     GENERATE DET-B (4): DET-B's own declarative executes the
      *>     SUPPRESS during DET-B's instance: suppressed.    -> nothing
      *>  3. WS-SUP = "N". GENERATE DET-B (5): a NEW instance; the
      *>     earlier SUPPRESS does not carry over (GR2).      -> "B5"
      *> Fails if a SUPPRESS reached outside its group's own hook
      *> suppresses the next group presented (the defect: "A1", "A3" and
      *> "B5" were each lost) or if GR1/GR2 are not honoured at all
      *> ("B4" appears).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1186S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1186s.txt".
           SELECT CHK ASSIGN TO "pb1186s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-SUP  PIC X     VALUE "N".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       REPORT SECTION.
       RD  R-1.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
           02  COLUMN 2 PIC 9 SOURCE WS-N.
       01  DET-B TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
           02  COLUMN 2 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP-A SECTION.
           USE BEFORE REPORTING DET-A.
       SUP-A-P.
           PERFORM SUP-B.
       SUP-B SECTION.
           USE BEFORE REPORTING DET-B.
       SUP-B-P.
           IF WS-SUP = "Y"
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE "Y" TO WS-SUP.
           PERFORM SUP-B.
           MOVE "N" TO WS-SUP.
           ADD 1 TO WS-N.
           GENERATE DET-A.
           ADD 1 TO WS-N.
           GENERATE DET-B.
           MOVE "Y" TO WS-SUP.
           ADD 1 TO WS-N.
           GENERATE DET-A.
           ADD 1 TO WS-N.
           GENERATE DET-B.
           MOVE "N" TO WS-SUP.
           ADD 1 TO WS-N.
           GENERATE DET-B.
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
           DISPLAY "[" WS-LINE(1:2) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1186S.
      *>--- test
      *> id: l1c31_suppress_inhibits_advance_nextgroup_lc
      *> rules: [GR-14.9.45.4-3]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.45.4 3) b)-e) — SUPPRESS inhibits page advance, NEXT
      *> GROUP and LINE-COUNTER changes, but not control-break
      *>    processing.
      *> Rule 3): "When the SUPPRESS statement is executed, the
      *>    following
      *> report group functions are inhibited: ... b) Any page advance
      *> associated with the report group. c) The processing of any NEXT
      *> GROUP clause in the report group. d) Any changes to
      *>    LINE-COUNTER
      *> associated with the report group. e) If the associated report
      *> group is a detail, the SUPPRESS statement does not affect the
      *> sensing for control breaks or the subsequent control break
      *> processing."  ((a), no printing, is
      *>    conformance:cases/13.18.16-CONTROL/rw_suppress)
      *> cite.py --check 14.9.45.4 "Any page advance associated with the
      *>   report group."           -> OK  §2023:14.9.45.4 GR3b
      *> cite.py --check 14.9.45.4 "The processing of any NEXT GROUP
      *>   clause in the report group." -> OK  §2023:14.9.45.4 GR3c
      *> cite.py --check 14.9.45.4 "Any changes to LINE-COUNTER
      *>   associated with the report group." -> OK  §2023:14.9.45.4 GR3d
      *> cite.py --check 14.9.45.4 "the SUPPRESS statement does not
      *>   affect the sensing for control breaks" -> OK  §2023:14.9.45.4 GR3
      *>    e)
      *> Layout rules used (all §2023:13.18 / §2023:14.9.16, 2023 text):
      *>  PAGE LIMIT 12 HEADING 1 FIRST DETAIL 2 LAST DETAIL 7 FOOTING
      *>    9;
      *>  LAST CONTROL HEADING omitted = LAST DETAIL 7 (13.18.39.4
      *>    GR3c).
      *>  Lower limits: CH 7, DE 7, CF 9 (13.18.57 GR8 d/e/f).
      *>  Relative body group: fit test trial = LINE-COUNTER + 1,
      *>    success
      *>  iff <= lower limit (13.18.35.4 GR4c); line = FIRST DETAIL if
      *>    the
      *>  first body group on the page, else LINE-COUNTER + 1 (GR5b3).
      *>  DE NEXT GROUP PLUS 1: LC+1 if < FOOTING 9 (13.18.37.4 GR4b).
      *>  Page advance: PAGE-COUNTER + 1, LINE-COUNTER 0 (14.9.16.4
      *>    GR6).
      *> USE BEFORE REPORTING DET-A suppresses when WS-HIDE = 1; the CH
      *> and CF declaratives DISPLAY when those groups are produced.
      *> Main DISPLAYs LINE-COUNTER/PAGE-COUNTER after each GENERATE.
      *> Derivation (INITIATE: LC 0, PC 1):
      *>  G1 grp 1 shown: CH first body group -> line 2 ("CH"); DE fit
      *>     3<=7, line 3, NEXT GROUP -> LC 4.          G1 LC= 4 PC= 1
      *>  G2 SUPPRESSED: no LC change (d), no NEXT GROUP (c) -> LC 4
      *>     (printing it would give 5, +NEXT GROUP 6). G2 LC= 4 PC= 1
      *>  G3 shown: fit 5<=7, line 5, NG -> 6.          G3 LC= 6 PC= 1
      *>  G4 shown: fit 7<=7, line 7, NG -> 8.          G4 LC= 8 PC= 1
      *>  G5 SUPPRESSED: its fit test (9 > 7) would advance the page;
      *>     (b) inhibits it: PC stays 1, LC stays 8.   G5 LC= 8 PC= 1
      *>  G6 grp 2, SUPPRESSED detail: the break is still sensed and
      *>     processed (e): CF grp 1 declarative sees LC 8 ("CF LC= 8"),
      *>     CF fit 9<=9 prints on line 9; CH grp 2 ("CH") fit 10 > 7 ->
      *>     page advance PC 2, LC 0, CH first body group -> line 2; the
      *>     suppressed DE leaves LC 2.                 G6 LC= 2 PC= 2
      *>  TERMINATE: CF grp 2 declarative sees LC 2 ("CF LC= 2").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C31D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1C31D.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-SUP.
       WORKING-STORAGE SECTION.
       01 WS-GRP  PIC 9  VALUE 0.
       01 WS-AMT  PIC 99 VALUE 0.
       01 WS-HIDE PIC 9  VALUE 0.
       01 W-LC    PIC 99.
       01 W-PC    PIC 99.
       01 W-TAG   PIC XX.
       01  W-LC-E PIC Z9.
       01  W-PC-E PIC Z9.
       REPORT SECTION.
       RD R-SUP CONTROL IS WS-GRP
           PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 7 FOOTING 9.
       01 CH-G TYPE CH WS-GRP LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH ".
          02 COLUMN 4 PIC 9 SOURCE IS WS-GRP.
       01 DET-A TYPE DE LINE PLUS 1 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "AMT=".
          02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       01 CF-G TYPE CF WS-GRP LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CF ".
          02 COLUMN 4 PIC 9 SOURCE IS WS-GRP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUP-SECTION SECTION.
           USE BEFORE REPORTING DET-A.
       SUP-PARA.
           IF WS-HIDE = 1
               SUPPRESS PRINTING
           END-IF.
       CH-SECTION SECTION.
           USE BEFORE REPORTING CH-G.
       CH-PARA.
           DISPLAY "CH".
       CF-SECTION SECTION.
           USE BEFORE REPORTING CF-G.
       CF-PARA.
           MOVE LINE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "CF LC=" W-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-SUP.
           MOVE 1 TO WS-GRP.
           MOVE 1 TO WS-AMT. MOVE 0 TO WS-HIDE. MOVE "G1" TO W-TAG.
           PERFORM GEN-SHOW.
           MOVE 2 TO WS-AMT. MOVE 1 TO WS-HIDE. MOVE "G2" TO W-TAG.
           PERFORM GEN-SHOW.
           MOVE 3 TO WS-AMT. MOVE 0 TO WS-HIDE. MOVE "G3" TO W-TAG.
           PERFORM GEN-SHOW.
           MOVE 4 TO WS-AMT. MOVE 0 TO WS-HIDE. MOVE "G4" TO W-TAG.
           PERFORM GEN-SHOW.
           MOVE 5 TO WS-AMT. MOVE 1 TO WS-HIDE. MOVE "G5" TO W-TAG.
           PERFORM GEN-SHOW.
           MOVE 2 TO WS-GRP.
           MOVE 6 TO WS-AMT. MOVE 1 TO WS-HIDE. MOVE "G6" TO W-TAG.
           PERFORM GEN-SHOW.
           TERMINATE R-SUP.
           CLOSE RPT.
           DISPLAY "END".
           EXIT PROGRAM.
       GEN-SHOW.
           GENERATE DET-A.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-LC TO W-LC-E
           MOVE W-PC TO W-PC-E
           DISPLAY W-TAG " LC=" W-LC-E " PC=" W-PC-E.
       END PROGRAM L1C31D.
      *>--- test
      *> id: l1c31-suppress-outside-use-before-reporting
      *> rules: [SR-14.9.45.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.45.3 SR1 — SUPPRESS written in a nondeclarative
      *> procedure (not a USE BEFORE REPORTING procedure).
      *> Rule: "The SUPPRESS statement may appear only in a USE BEFORE
      *> REPORTING procedure."
      *> cite.py --check 14.9.45.3 "The SUPPRESS statement may appear
      *>   only in a USE BEFORE REPORTING procedure."
      *>   -> OK  §2023:14.9.45.3 SR1  (Syntax rule)
      *> The program is otherwise a valid Report Writer program (the
      *> same shape as conformance:cases/13.18.16-CONTROL/rw_suppress with the SUPPRESS
      *> moved out of its declarative into MAIN-PARA and no
      *> DECLARATIVES at all), so the only reason to reject it is SR1:
      *> expect COBOL1581 (report-suppress-context).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C31C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1C31C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-SUP.
       WORKING-STORAGE SECTION.
       01 WS-AMT  PIC 99 VALUE 0.
       REPORT SECTION.
       RD R-SUP
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "AMT=".
          02 COLUMN 5 PIC 99 SOURCE IS WS-AMT.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-SUP.
           MOVE 10 TO WS-AMT.
           SUPPRESS PRINTING.
           GENERATE DET-A.
           TERMINATE R-SUP.
           CLOSE RPT.
           STOP RUN.
