      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_l1c33_terminate_multi_order_no_close
      *> rules: [1985-FMT-XIII.4.7.2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c33_terminate_multi_order_no_close, whose rows are
      *>   the later editions' successors of the 1985 rows named
      *>   in `rules`.
      *>   1985-FMT-XIII.4.7.2: the general format of clause
      *>     XIII.4.7.2 of the 1985 standard (the row's own id).
      *> ISO §2023:14.9.46.4 GR4/GR6 — multi-name TERMINATE order; no CLOSE
      *> General format §2023:14.9.46.2: TERMINATE { report-name-1 } ...
      *>   cite.py: OK  §2023:14.9.46.2   (General format)
      *> GR4 sentence 1: "The result of executing a TERMINATE statement
      *> in which more than one report-name-1 is specified is as though
      *> a separate TERMINATE statement had been executed for each
      *> report-name-1 in the same order as specified in the statement."
      *>   cite.py: OK  §2023:14.9.46.4 GR4  (General rules)
      *> GR6: "The TERMINATE statement does not close the file
      *> associated with report-name-1."
      *>   cite.py: OK  §2023:14.9.46.4 GR6  (General rules)
      *> Supporting: §2023:14.9.46.4 GR3c "The report footing is printed,
      *> if defined." (cite.py: OK  §2023:14.9.46.4 GR3c) - each report
      *> had a GENERATE, so each TERMINATE prints its RF; §2023:14.9.49.4
      *> GR8 "The declarative is invoked just before the named report
      *> group is produced" (cite.py: OK  §2023:14.9.49.4 GR8) - the USE
      *> BEFORE REPORTING declaratives make each RF's production order
      *> visible on DISPLAY.
      *> DERIVATION. R-A is declared first, R-B second; the statement
      *> names them R-B R-A. GR4: TERMINATE R-B runs first, so RF-B's
      *> declarative prints "RF-B" before "RF-A". (An implementation
      *> terminating in declaration order, or in reverse written order,
      *> prints RF-A first.) GR6: both files are still open, so the
      *> later INITIATE R-A / GENERATE / TERMINATE R-A works and prints
      *> "RF-A" again, and CLOSE of each file succeeds with status 00
      *> (a CLOSE of a file that TERMINATE had closed would give 42).
      *> EDITION: Report Writer, USE BEFORE REPORTING and FILE STATUS
      *> are all COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33A85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "L1C33AA.RPT" FILE STATUS IS FSA.
           SELECT RPTB ASSIGN TO "L1C33AB.RPT" FILE STATUS IS FSB.
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       WORKING-STORAGE SECTION.
       01 FSA PIC XX.
       01 FSB PIC XX.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       01 FA TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       01 FB TYPE RF LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RFB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA SECTION.
           USE BEFORE REPORTING FA.
       UA-P.
           DISPLAY "RF-A".
       UB SECTION.
           USE BEFORE REPORTING FB.
       UB-P.
           DISPLAY "RF-B".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-A R-B.
           GENERATE DA.
           GENERATE DB.
           TERMINATE R-B R-A.
           DISPLAY "TERMINATED".
           INITIATE R-A.
           GENERATE DA.
           TERMINATE R-A.
           CLOSE RPTA.
           DISPLAY "CLOSE A FS=" FSA.
           CLOSE RPTB.
           DISPLAY "CLOSE B FS=" FSB.
           EXIT PROGRAM.
       END PROGRAM L1C33A85.
      *>--- test
      *> id: g85_bf35_03
      *> rules: [1985-GR-XIII.4.7.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.7.4 GR1 - TERMINATE produces every control
      *> footing beginning with the minor one, then the report footing,
      *> and makes the prior control values available to their SOURCE
      *> clauses and USE procedures as though the most major control
      *> had broken. Pinned by the lines after T: CF2, CF1, CFF, RF in
      *> that order (USE lines and file lines 19 to 22), each showing
      *> C+5 although K1 K2 hold D+9.
      *>
      *> SCENARIO. CONTROLS ARE FINAL K1 K2 (K1 PIC X major, K2 PIC S9
      *> SIGN LEADING SEPARATE minor). Every group is LINE PLUS 1 in an
      *> unpaged report (§1985:XIII.3.8.4 GR3) and has a USE BEFORE
      *> REPORTING procedure that DISPLAYs its tag and K1 K2
      *> (§1985:XIII.3.20.4 GR9 a, GR10 c, GR11 b: the USE procedure
      *> runs before the group is presented). Values per GENERATE: G1
      *> A+1, G2 A+2, G3 A+2, G4 B+2, G5 C+5; before TERMINATE D+9. The
      *> report file is read back and each line shown as R P<page>
      *> L<line> <text>; its COLUMN 5/6 SOURCE K1 K2 shows the values
      *> the SOURCE clauses saw.
      *>
      *> DERIVATION. G1, the chronologically first GENERATE: CH FINAL,
      *> CH K1, CH K2 major to minor, then the detail (§1985:XIII.4.3.4
      *> GR5), with the current values A+1, and the RWCS saves A,+1.
      *> G2: K2 changed, K1 did not, so the break is at the K2 level:
      *> CF K2 with the prior values A+1 (§1985:XIII.3.20.4 GR13a,
      *> then CH K2 and the detail with the current A+2 (GR13 c); K1's
      *> groups are not processed (§1985:XIII.4.3.4 GR6 a 2) and 3):
      *> only groups not more major than the highest break level); the
      *> saved set becomes A,+2. G3: no change, no break: the detail
      *> alone. G4: K1 changed (K2 did not): the break is associated
      *> with the HIGHEST level changed, K1, so CF K2 then CF K1 (minor
      *> to major) with the prior A+2, then CH K1, CH K2 (major to
      *> minor) with B+2. G5: both changed: the same shape at the K1
      *> level, prior B+2, current C+5. TERMINATE (values now D+9):
      *> every control footing, minor first, CF K2, CF K1, CF FINAL,
      *> then the report footing, all with the prior set C+5 as though
      *> a break in the most major control had been sensed
      *> (§1985:XIII.4.7.4 GR1, §1985:XIII.3.20.4 GR13b. The file
      *> holds the 22 lines in that order, LINE PLUS 1 each
      *> (§1985:XIII.3.10.8 GR4d.
      *>
      *> Fails if the hierarchy is misordered (a CF K1 at G2, CH groups
      *> minor first, CF groups major first), if a break is sensed at
      *> G3, if the prior values are not saved anew at each break (G4's
      *> CF would show A+1), if a control footing or the report footing
      *> sees current instead of prior values (D+9 at TERMINATE, B+2 at
      *> G4), or if a heading or detail sees prior values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3503.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3503.txt".
           SELECT CHKR ASSIGN TO "g85bf3503.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHKR.
       01  CHKR-REC      PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-B            PIC X.
       01  WS-I            PIC 99    VALUE 0.
       01  WS-E            PIC 99    VALUE 0.
       01  WS-P            PIC 9     VALUE 1.
       01  WS-L            PIC 99    VALUE 1.
       01  WS-TAG          PIC X     VALUE SPACE.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  KEYS.
           05  K1          PIC X     VALUE "A".
           05  K2          PIC S9 SIGN LEADING SEPARATE VALUE +1.
       01  K2-E PIC +9.
       01  WS-P-E PIC X.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL K1 K2.
       01  CHF TYPE CONTROL HEADING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHF".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CH1 TYPE CONTROL HEADING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CH1".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CH2 TYPE CONTROL HEADING K2 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CH2".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  DTL TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CF2 TYPE CONTROL FOOTING K2 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CF2".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CF1 TYPE CONTROL FOOTING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CF1".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CFF TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFF".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  RFT TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-CHF SECTION.
           USE BEFORE REPORTING CHF.
       U-CHF-P.
           MOVE K2 TO K2-E
           DISPLAY "CHF " K1 K2-E.
       U-CH1 SECTION.
           USE BEFORE REPORTING CH1.
       U-CH1-P.
           MOVE K2 TO K2-E
           DISPLAY "CH1 " K1 K2-E.
       U-CH2 SECTION.
           USE BEFORE REPORTING CH2.
       U-CH2-P.
           MOVE K2 TO K2-E
           DISPLAY "CH2 " K1 K2-E.
       U-DTL SECTION.
           USE BEFORE REPORTING DTL.
       U-DTL-P.
           MOVE K2 TO K2-E
           DISPLAY "DE  " K1 K2-E.
       U-CF2 SECTION.
           USE BEFORE REPORTING CF2.
       U-CF2-P.
           MOVE K2 TO K2-E
           DISPLAY "CF2 " K1 K2-E.
       U-CF1 SECTION.
           USE BEFORE REPORTING CF1.
       U-CF1-P.
           MOVE K2 TO K2-E
           DISPLAY "CF1 " K1 K2-E.
       U-CFF SECTION.
           USE BEFORE REPORTING CFF.
       U-CFF-P.
           MOVE K2 TO K2-E
           DISPLAY "CFF " K1 K2-E.
       U-RFT SECTION.
           USE BEFORE REPORTING RFT.
       U-RFT-P.
           MOVE K2 TO K2-E
           DISPLAY "RF  " K1 K2-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           DISPLAY "G1".
           GENERATE DTL.
           DISPLAY "G2".
           MOVE 2 TO K2.
           GENERATE DTL.
           DISPLAY "G3".
           GENERATE DTL.
           DISPLAY "G4".
           MOVE "B" TO K1.
           GENERATE DTL.
           DISPLAY "G5".
           MOVE "C" TO K1.
           MOVE 5 TO K2.
           GENERATE DTL.
           DISPLAY "T".
           MOVE "D" TO K1.
           MOVE 9 TO K2.
           TERMINATE R.
           CLOSE PRT.
           PERFORM READ-R.
           EXIT PROGRAM.
       READ-R.
           MOVE "R" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKR.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKR
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKR-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKR.
           PERFORM SHOW-LINE.
       RESET-RB.
           MOVE "N" TO WS-EOF.
           MOVE 1 TO WS-P.
           MOVE 1 TO WS-L.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
           MOVE SPACES TO WS-LINE.
       TAKE-BYTE.
           IF WS-B = SYM-LF
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF WS-B = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-P
                   MOVE 1 TO WS-L
               ELSE
                   IF WS-B NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE (WS-I:1)
                       IF WS-B NOT = SPACE
                           MOVE WS-I TO WS-E
                       END-IF
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               MOVE WS-P TO WS-P-E
               MOVE WS-L TO WS-L-E
               DISPLAY WS-TAG " P" WS-P-E " L" WS-L-E " "
                   WS-LINE (1:WS-E)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
       END PROGRAM G85BF3503.
      *>--- test
      *> id: g85_f01_03
      *> rules: [1985-GR-XIII.4.7.4-2, 1985-GR-XIII.4.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.7.4 GR3 - when the RWCS must advance to a new page
      *> to present a body group it processes the page footing and page
      *> heading: during GENERATE (the 4th detail) and during TERMINATE
      *> (CF FINAL, LINE PLUS 2, does not fit above FOOTING 5).
      *> §1985:XIII.4.7.4 GR2 - R2 is initiated and terminated with no
      *> GENERATE: TERMINATE produces no group and does no related
      *> processing (no USE procedure runs, no page advance).
      *> PAGE 6, HEADING 1, FIRST DETAIL 2, LAST DETAIL 4, FOOTING 5.
      *> Detail fit: trial sum LINE-COUNTER + 1 must not exceed LAST
      *> DETAIL 4; CF FINAL: LINE-COUNTER + 2 must not exceed FOOTING 5
      *> (§1985:XIII.3.10.8 GR3b. A USE BEFORE REPORTING procedure runs
      *> before its group is produced (§1985:XIII.4.9.4 GR4); PAGE-COUNTER
      *> steps and LINE-COUNTER is reset to zero on each page advance.
      *> A compiler that skips PF/PH on either advance, or produces any R2
      *> group, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0103.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85F0103.TXT".
           SELECT RPT2-FILE ASSIGN TO "G85F0103B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       FD  RPT2-FILE
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-LC                   PIC 99.
       01  WS-PC                   PIC 9.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1
           CONTROL IS FINAL
           PAGE LIMIT IS 6 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 4
           FOOTING 5.
       01  PH1 TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PH".
       01  DE1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
       01  CFF TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CF FINAL".
       01  PF1 TYPE IS PAGE FOOTING LINE NUMBER IS 6.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PF".
       RD  R2
           CONTROL IS FINAL
           PAGE LIMIT IS 6 LINES
           HEADING 1
           FIRST DETAIL 2
           LAST DETAIL 4
           FOOTING 5.
       01  PH2 TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PH".
       01  DE2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
       01  CFF2 TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CF FINAL".
       01  PF2 TYPE IS PAGE FOOTING LINE NUMBER IS 6.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH1 SECTION.
           USE BEFORE REPORTING PH1.
       U-PH1-P.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 PH       " "PG " WS-PC-E " LC " WS-LC-E.
       U-DE1 SECTION.
           USE BEFORE REPORTING DE1.
       U-DE1-P.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 DE       " "PG " WS-PC-E " LC " WS-LC-E.
       U-CFF SECTION.
           USE BEFORE REPORTING CFF.
       U-CFF-P.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CF FINAL " "PG " WS-PC-E " LC " WS-LC-E.
       U-PF1 SECTION.
           USE BEFORE REPORTING PF1.
       U-PF1-P.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 PF       " "PG " WS-PC-E " LC " WS-LC-E.
       U-PH2 SECTION.
           USE BEFORE REPORTING PH2.
       U-PH2-P.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 PH       " "PG " WS-PC-E " LC " WS-LC-E.
       U-DE2 SECTION.
           USE BEFORE REPORTING DE2.
       U-DE2-P.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 DE       " "PG " WS-PC-E " LC " WS-LC-E.
       U-CFF2 SECTION.
           USE BEFORE REPORTING CFF2.
       U-CFF2-P.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 CF FINAL " "PG " WS-PC-E " LC " WS-LC-E.
       U-PF2 SECTION.
           USE BEFORE REPORTING PF2.
       U-PF2-P.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 PF       " "PG " WS-PC-E " LC " WS-LC-E.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT2-FILE.
           INITIATE R1.
           PERFORM 6 TIMES
               GENERATE DE1
           END-PERFORM.
           DISPLAY "R1 BEFORE TERMINATE".
           TERMINATE R1.
           MOVE PAGE-COUNTER OF R1 TO WS-PC.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 TERMINATED PG " WS-PC-E " LC " WS-LC-E.
           INITIATE R2.
           TERMINATE R2.
           MOVE PAGE-COUNTER OF R2 TO WS-PC.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 TERMINATED PG " WS-PC-E " LC " WS-LC-E.
           CLOSE RPT-FILE RPT2-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F0103.
      *>--- test
      *> id: 1985-GR-XIII_4_7_4-4
      *> rules: [1985-GR-XIII.4.7.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.7.4 GR4 (THE TERMINATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMT.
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
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           INITIATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "TERMINATE OK".
           EXIT PROGRAM.
       END PROGRAM TERMT.
      *>--- test
      *> id: 1985-GR-XIII_4_7_4-6
      *> rules: [1985-GR-XIII.4.7.4-6]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.7.4 GR6 (THE TERMINATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTFILE
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE STATUS " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM TERMTST.
      *>--- test
      *> id: g85_f31_04
      *> rules: [1985-SR-XIII.4.7.3-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.7.3 SR1 - TERMINATE names report-names each defined by a
      *> report description entry (RD) in the Report Section; two in one
      *> statement. cite.py --check: OK §1985:XIII.4.7.3 SR1 "Report-name-1 must
      *> be defined by a report description entry in the Report Section of the
      *> Data Division."
      *> §1985:XIII.4.7.4 GR1 (cite.py: OK): "Then the report footing report
      *> group is produced."; GR5 (cite.py: OK): the result is the same as if a
      *> separate TERMINATE statement had been written for each report-name in
      *> the same order.
      *> DERIVATION. One detail of each report, then TERMINATE R-A R-B: R-A's
      *> report footing then R-B's. File read back: [A] [B] [END A] [END B].
      *> Each leg can fail: a refusal of TERMINATE R-A R-B, a report it did
      *> not terminate (no footing), or the footings in the wrong order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3104.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3104.TXT".
           SELECT CHK ASSIGN TO "G85F3104.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-A R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-A.
       01  DTL-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "A".
       01  TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "END A".
       RD  R-B.
       01  DTL-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "B".
       01  TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "END B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R-A R-B.
           GENERATE DTL-A.
           GENERATE DTL-B.
           TERMINATE R-A R-B.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           MOVE "N" TO WS-EOF.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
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
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3104.
