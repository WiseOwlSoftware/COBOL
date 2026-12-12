      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5775-generate-homonym-85
      *> rules: [1985-FMT-XIII.4.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK): "For each nonunique
      *> user-defined name that is explicitly referenced, uniqueness must be
      *> established through a sequence of qualifiers which precludes any
      *> ambiguity of reference." Working-Storage DA and report group DA are two
      *> declarations of one user-defined name, and GENERATE DA
      *> names it unqualified: the program is refused, and DA OF R1 is the
      *> spelling of the report entry. A compiler that resolves the report
      *> group name in a namespace of its own compiles it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 DA PIC X VALUE "W".
       REPORT SECTION.
       RD R-1.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DA.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: w85_l1c12_generate_detail_and_summary
      *> rules: [1985-FMT-XIII.4.3.2, 1985-GR-XIII.3.15.4-1]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c12_generate_detail_and_summary, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   1985-FMT-XIII.4.3.2: the general format of clause
      *>     XIII.4.3.2 of the 1985 standard (the row's own id).
      *>   §1985:XIII.3.15.4 GR1 "A LINE NUMBER clause must be
      *>     specified to establish each print line of a"
      *> ISO §2023:14.9.16.2 / §2023:14.9.16.4 GR2 — GENERATE data-name-1 and
      *>   GENERATE report-name-1 (summary reporting)
      *>
      *> FORMAT (§2023:14.9.16.2): GENERATE { data-name-1 | report-name-1 } —
      *>   both alternatives are written below:
      *> GENERATE DE1 (a detail report group, SR1) and GENERATE R-1 (a
      *>   report-name whose RD has a CONTROL
      *> clause, SR2).
      *>   cite.py --check 14.9.16.2 "GENERATE"
      *>     -> OK  §2023:14.9.16.2   (General format)
      *>   cite.py --check 14.9.16.3 "Data-name-1 shall name a detail
      *>     report group."
      *>     -> OK  §2023:14.9.16.3 SR1  (Syntax rules)
      *>   cite.py --check 14.9.16.3 "Report-name-1 may be used only if
      *>     the referenced report description
      *>     entry contains a CONTROL clause."  -> OK  §2023:14.9.16.3 SR2
      *>       (Syntax rules)
      *> GR2: "Execution of a GENERATE report-name-1 statement results
      *>   in the same processing as for a
      *> GENERATE data-name statement for the same report, except that
      *>   no detail is printed."
      *>   cite.py --check 14.9.16.4 "Execution of a GENERATE
      *>     report-name-1 statement results in the same
      *>     processing as for a GENERATE data-name statement for the
      *>       same report, except that no detail is
      *>     printed."  -> OK  §2023:14.9.16.4 GR2  (General rules)
      *> GR4 c)/d) (first GENERATE after INITIATE): "each control
      *>   heading is printed, wherever defined, in
      *> order from major to minor" ... "The specified detail is
      *>   printed, unless summary reporting is
      *> specified."  (cite.py prints these sub-items under the label
      *>   "4) a)")
      *>   cite.py --check 14.9.16.4 "each control heading is printed,
      *>     wherever defined, in order from major
      *>     to minor"  -> OK  §2023:14.9.16.4 GR4a  (General rules)
      *>   cite.py --check 14.9.16.4 "The specified detail is printed,
      *>     unless summary reporting is
      *>     specified."  -> OK  §2023:14.9.16.4 GR4a  (General rules)
      *> GR5 a)/b) (subsequent GENERATEs): "each control footing and
      *>   control heading is printed, if defined,
      *> up to the level of the control break" and the detail unless
      *>   summary reporting.
      *>   cite.py --check 14.9.16.4 "each control footing and control
      *>     heading is printed, if defined, up to
      *>     the level of the control break"  -> OK  §2023:14.9.16.4 GR5a
      *>       (General rules)
      *>
      *> The report is not divided into pages (no PAGE clause), so no
      *>   page heading/footing/fit test applies
      *> (GR6).  Every group is LINE PLUS 1, so each printed group is
      *>   one line.  The report file is read back
      *> byte by byte and each non-empty line is DISPLAYed.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT (K1 is the only control):
      *>   K1=1, GENERATE R-1  : the chronologically first GENERATE ->
      *>     GR4 c) prints CH1 ("CH1"), GR4 d)
      *>                         prints NO detail (summary reporting).
      *>                           => CH1
      *>   K1=1, GENERATE DE1  : no break; GR5 b) prints the detail.
      *>     => DE1
      *>   K1=2, GENERATE R-1  : break on K1 -> GR5 a) CF1 then CH1 (now
      *>     K1=2);
      *>                         GR5 b) NO detail.
      *>                           => CF, CH2
      *>   K1=2, GENERATE DE1  : no break; detail.
      *>     => DE2
      *>   K1=2, GENERATE R-1  : no break, summary -> nothing at all (a
      *>     wrong implementation that printed the
      *>                         detail would add a second DE2 here).
      *>   TERMINATE           : final control footing CF1 (§2023:14.9.46.4).
      *>     => CF
      *> The CF line carries only a literal so it does not depend on the
      *>   §2023:13.18.16 prior-value rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12A85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "L1C12A.RPT".
           SELECT CHK ASSIGN TO "L1C12A.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K1      PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS K1.
       01  CH1 TYPE CONTROL HEADING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CH".
           02  COLUMN 3 PIC 9 SOURCE K1.
       01  DE1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
           02  COLUMN 3 PIC 9 SOURCE K1.
       01  CF1 TYPE CONTROL FOOTING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE R-1.
           GENERATE DE1.
           MOVE 2 TO K1.
           GENERATE R-1.
           GENERATE DE1.
           GENERATE R-1.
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
           PERFORM SHOW-LINE.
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
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM L1C12A85.
      *>--- test
      *> id: g85_f29_05
      *> rules: [1985-GR-XIII.4.3.4-2, 1985-GR-XIII.4.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR5 - the chronologically first GENERATE
      *>   processes, in order: a. the report heading, b. the page
      *>   heading, c. "ALL control heading report groups are
      *>   processed from major to minor", d. the designated detail.
      *>   Pinned by the first five USE lines: U-RH, U-PH, U-CHF,
      *>   U-CHK, U-DB (a later GENERATE runs none of a-c again).
      *> §1985:XIII.4.3.4 GR2 - "Normally, the execution of a GENERATE
      *>   data-name-1 statement causes the report writer control
      *>   system to present the designated detail report group."
      *>   Two detail groups; each GENERATE runs the USE procedure of
      *>   the group it names, and the read-back shows that group's
      *>   line, not the other's.
      *> DERIVATION. PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST
      *> DETAIL 15 FOOTING 18. RH is LINE 1 and PH LINE 2 (absolute,
      *> §1985:XIII.3.15.4 GR3), CHF LINE 5 and CHK LINE 6 (absolute,
      *> fit test 3a of §1985:XIII.3.10.8: LC < integer). Then:
      *>   GENERATE DE-B (LINE PLUS 2): a body group is on the page,
      *>     LC 6 + 2 = line 8 (GR4b of §1985:XIII.3.10.8). LC 8.
      *>   GENERATE DE-A (LINE PLUS 1): 8 + 1 = line 9. LC 9.
      *>   GENERATE DE-B: 9 + 2 = line 11. LC 11.
      *> No footing is defined, so TERMINATE presents nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2905.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2905.txt".
           SELECT CHK ASSIGN TO "g85f2905.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC         PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K            PIC X     VALUE "1".
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-I            PIC 99    VALUE 0.
       01  WS-LN           PIC 99    VALUE 0.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-K
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 15 FOOTING 18.
       01  RH-G TYPE RH LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH-G TYPE PH LINE 2.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  CHF-G TYPE CH FINAL LINE 5.
           02  COLUMN 1 PIC X(3) VALUE "CHF".
       01  CHK-G TYPE CH WS-K LINE 6.
           02  COLUMN 1 PIC X(3) VALUE "CHK".
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DE-A".
       01  DE-B TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC X(4) VALUE "DE-B".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH SECTION.
           USE BEFORE REPORTING RH-G.
       U-RH-P.
           DISPLAY "U-RH".
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           DISPLAY "U-PH".
       U-CHF SECTION.
           USE BEFORE REPORTING CHF-G.
       U-CHF-P.
           DISPLAY "U-CHF".
       U-CHK SECTION.
           USE BEFORE REPORTING CHK-G.
       U-CHK-P.
           DISPLAY "U-CHK".
       U-DA SECTION.
           USE BEFORE REPORTING DE-A.
       U-DA-P.
           DISPLAY "U-DA".
       U-DB SECTION.
           USE BEFORE REPORTING DE-B.
       U-DB-P.
           DISPLAY "U-DB".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DE-B.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DE-A.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DE-B.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           TERMINATE RPT.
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
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85F2905.
      *>--- test
      *> id: g85_bf35_02
      *> rules: [1985-GR-XIII.4.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR3 - the first GENERATE saves the control
      *> values; the second and later GENERATEs test against that set
      *> until a break; at a break the new set is saved and used
      *> thereafter. Pinned by G3 (compared with the set saved at G2's
      *> break: no break), G4 (the footings show A+2, the set saved at
      *> G2's break, not G1's A+1) and G5 (they show B+2, the set saved
      *> at G4's break). K1 K2 hold Z+0 at INITIATE and are set to
      *> A+1 only after it, so G2's CF2 showing A+1 (a save at INITIATE
      *> would give a K1-level break at G2 with prior values Z+0:
      *> CF2 Z+0, CF1 Z+0, CH1 A+2) proves the first GENERATE saves.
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
       PROGRAM-ID. G85BF3502.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3502.txt".
           SELECT CHKR ASSIGN TO "g85bf3502.txt".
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
           05  K1          PIC X     VALUE "Z".
           05  K2          PIC S9 SIGN LEADING SEPARATE VALUE +0.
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
           MOVE "A" TO K1.
           MOVE 1 TO K2.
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
       END PROGRAM G85BF3502.
      *>--- test
      *> id: g85_f29_07
      *> rules: [1985-GR-XIII.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR4 - "an automatic function of the report
      *> writer control system is to process page heading and page
      *> footing report groups, if defined, when the report writer
      *> control system must advance the report to a new page for the
      *> purpose of presenting a body group." Both a page heading and
      *> a page footing are defined, and both are processed on the
      *> advance (U-PF, then U-PH); the body group that forces the
      *> advance is a control footing produced by GENERATE.
      *> DERIVATION. PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2 LAST
      *> DETAIL 6 FOOTING 7; PH LINE 1, DE LINE PLUS 1, CF LINE PLUS
      *> 2, PF LINE 9.
      *>   First GENERATE: page heading processed (U-PH PC 1 LC 0,
      *>     §1985:XIII.4.3.4 GR5b), presented on line 1.
      *>   GENERATE x5 (K = A): first detail on line 2 (LC 1 < FIRST
      *>     DETAIL, §1985:XIII.3.10.8 GR4b), then 3, 4, 5, 6 (each
      *>     trial sum <= LAST DETAIL 6). LC 6.
      *>   K = B, GENERATE: control break, CF processed: U-CF; fit
      *>     test 3b: 6 + 2 = 8 > FOOTING 7 (the CF's lower limit,
      *>     GR2), so page advance: U-PF PC 1 LC 6, page advance (PC 2,
      *>     LC 0), U-PH PC 2 LC 0, PH on line 1; CF is the first
      *>     body group of page 2: line 2 (GR4b), LC 2 (GR6d). Then
      *>     U-DE B; 2 + 1 = 3.
      *>     PC 2, LC 3.
      *> The PF and PH USE lines are shown only before TERMINATE.
      *> Fails if the page footing or the page heading is not
      *> processed on the advance, or if the counters show no advance.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2907.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2907.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-K            PIC X     VALUE "A".
       01  WS-SHOW         PIC X     VALUE "Y".
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-PC           PIC 99    VALUE 0.
       01  WS-J            PIC 9     VALUE 0.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-K
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 6 FOOTING 7.
       01  PH-G TYPE PH LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  DE-G TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
           02  COLUMN 4 PIC X SOURCE WS-K.
       01  CF-G TYPE CF WS-K LINE PLUS 2.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       01  PF-G TYPE PF LINE 9.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           IF WS-SHOW = "Y"
               MOVE PAGE-COUNTER TO WS-PC
               MOVE LINE-COUNTER TO WS-LC
               MOVE WS-PC TO WS-PC-E
               MOVE WS-LC TO WS-LC-E
               DISPLAY "U-PH PC " WS-PC-E " LC " WS-LC-E
           END-IF.
       U-DE SECTION.
           USE BEFORE REPORTING DE-G.
       U-DE-P.
           DISPLAY "U-DE " WS-K.
       U-CF SECTION.
           USE BEFORE REPORTING CF-G.
       U-CF-P.
           IF WS-SHOW = "Y"
               DISPLAY "U-CF"
           END-IF.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-P.
           IF WS-SHOW = "Y"
               MOVE PAGE-COUNTER TO WS-PC
               MOVE LINE-COUNTER TO WS-LC
               MOVE WS-PC TO WS-PC-E
               MOVE WS-LC TO WS-LC-E
               DISPLAY "U-PF PC " WS-PC-E " LC " WS-LC-E
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           PERFORM 5 TIMES
               GENERATE DE-G
           END-PERFORM.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           MOVE "B" TO WS-K.
           GENERATE DE-G.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER PC " WS-PC-E " LC " WS-LC-E.
           MOVE "N" TO WS-SHOW.
           TERMINATE RPT.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM G85F2907.
      *>--- test
      *> id: 1985-GR-XIII_4_3_4-6
      *> rules: [1985-GR-XIII.4.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR6 (THE GENERATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENSTP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GENSTP.RPT".
           SELECT IN-FILE ASSIGN TO "GENSTP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-MAJ PIC 9 VALUE 1.
       01  WS-MIN PIC 9 VALUE 1.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE WS-MAJ WS-MIN.
       01  CHA TYPE IS CONTROL HEADING WS-MAJ LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "CH-MAJ".
           05  COLUMN 8 PIC 9 SOURCE WS-MAJ.
       01  CHI TYPE IS CONTROL HEADING WS-MIN LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "CH-MIN".
           05  COLUMN 8 PIC 9 SOURCE WS-MIN.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC XX VALUE "DE".
           05  COLUMN 4 PIC 9 SOURCE WS-MAJ.
           05  COLUMN 6 PIC 9 SOURCE WS-MIN.
       01  CFI TYPE IS CONTROL FOOTING WS-MIN LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "CF-MIN".
           05  COLUMN 8 PIC 9 SOURCE WS-MIN.
       01  CFA TYPE IS CONTROL FOOTING WS-MAJ LINE PLUS 1.
           05  COLUMN 1 PIC X(6) VALUE "CF-MAJ".
           05  COLUMN 8 PIC 9 SOURCE WS-MAJ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           MOVE 2 TO WS-MIN.
           GENERATE DL.
           MOVE 2 TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL WS-EOF = "Y".
           PERFORM SHOW-PARA.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF IN-CH < SPACE
                   PERFORM SHOW-PARA
               ELSE
                   ADD 1 TO WS-LEN
                   MOVE IN-CH TO WS-LINE (WS-LEN:1).
       SHOW-PARA.
           IF WS-LEN > 0
               DISPLAY WS-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-LEN.
       END PROGRAM GENSTP.
      *>--- test
      *> id: 1985-GR-XIII_4_3_4-7
      *> rules: [1985-GR-XIII.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR7 (THE GENERATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE OMITTED
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "GENERATE OK".
           EXIT PROGRAM.
       END PROGRAM GENTEST.
      *>--- test
      *> id: g85_bf37_02
      *> rules: [1985-GR-XIII.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.4 GR7 - GENERATE executed only after INITIATE
      * and before TERMINATE, over two INITIATE/TERMINATE cycles of
      * one report. Each GENERATE presents its detail line and moves
      * LINE-COUNTER (no PAGE clause: line = LINE-COUNTER + 1,
      * §1985:XIII.3.10.8 GR4d), and the INITIATE between cycles
      * resets it to zero (§1985:XIII.4.4.4 GR1):
      *   GEN 01, GEN 02  first cycle; GEN 01  second cycle.
      * The read-back counts the tag bytes the three GENERATEs put in
      * the file (spaces and line or page controls are skipped):
      *   TAGS 03 AAB     two lines of cycle 1, one of cycle 2.
      * A GENERATE that presented nothing, or a second cycle whose
      * INITIATE did not reset LINE-COUNTER (GEN 03), fails a line.
      * Derivation: §1985:XIII.3.10.8 GR4d and GR6d, §1985:XIII.4.4.4
      * GR1b.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3702.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "G85BF3702.RPT".
           SELECT CHK ASSIGN TO "G85BF3702.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-TAG  PIC X VALUE "A".
       01  WS-EOF  PIC X VALUE "N".
       01  WS-N    PIC 99 VALUE 0.
       01  WS-TAGS PIC X(10) VALUE SPACES.
       01  WS-N-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-TAG.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R.
           GENERATE DL.
           PERFORM SHOW-LC.
           GENERATE DL.
           PERFORM SHOW-LC.
           TERMINATE R.
           MOVE "B" TO WS-TAG.
           INITIATE R.
           GENERATE DL.
           PERFORM SHOW-LC.
           TERMINATE R.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM READ-ONE UNTIL WS-EOF = "Y".
           CLOSE CHK.
           MOVE WS-N TO WS-N-E
           DISPLAY "TAGS " WS-N-E " " WS-TAGS (1:3).
           EXIT PROGRAM.
       SHOW-LC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "GEN " WS-LC-E.
       READ-ONE.
           READ CHK
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF CHK-REC = "A" OR CHK-REC = "B"
                   ADD 1 TO WS-N
                   MOVE CHK-REC TO WS-TAGS (WS-N:1).
       END PROGRAM G85BF3702.
      *>--- test
      *> id: g85_f31_01
      *> rules: [1985-SR-XIII.4.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.3.3 SR1 - GENERATE data-name-1 names a TYPE DETAIL report
      *> group, qualified by its report-name (OF and IN): the detail name DTL is
      *> declared in both reports R-A and R-B, so only the qualifier picks one.
      *> cite.py --check: OK §1985:XIII.4.3.3 SR1 "Data-name-1 must name a type
      *> detail report group and may be qualified by a report-name."
      *> §1985:XIII.4.3.4 GR2 (cite.py: OK): "the execution of a GENERATE
      *> data-name-1 statement causes the report writer control system to
      *> present the designated detail report group."
      *> DERIVATION. No PAGE clause, so each LINE PLUS 1 group is one line in
      *> execution order. GENERATE DTL OF R-A presents "A" (R-A's DTL), DTL IN
      *> R-B presents "B", DTL OF R-A again "A". The file is read back byte by
      *> byte (LF ends a line, CR dropped, empty lines not shown): [A] [B] [A].
      *> Each leg can fail: a refusal of the qualified data-name, or a binding
      *> of DTL to the wrong report, changes a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3101.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3101.TXT".
           SELECT CHK ASSIGN TO "G85F3101.TXT".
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
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "A".
       RD  R-B.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R-A.
           INITIATE R-B.
           GENERATE DTL OF R-A.
           GENERATE DTL IN R-B.
           GENERATE DTL OF R-A.
           TERMINATE R-A.
           TERMINATE R-B.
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
       END PROGRAM G85F3101.
      *>--- test
      *> id: 1985-SR-XIII_4_3_3-2
      *> rules: [1985-SR-XIII.4.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.3.3 SR2 (THE GENERATE STATEMENT). A refusal: the
      *> rule forbids line 22 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0899 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWGEN.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO PRINTER.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 WORKING-STORAGE SECTION.
001200 01  WS-KEY PIC X VALUE "A".
001300 REPORT SECTION.
001400 RD  RPT
001500     PAGE LIMIT IS 60 LINES.
001600 01  DET TYPE IS DETAIL LINE NUMBER IS 1.
001700     05  COLUMN 1 PIC X SOURCE WS-KEY.
001800 PROCEDURE DIVISION.
001900 MAIN-PARA.
002000     OPEN OUTPUT RPT-FILE.
002100     INITIATE RPT.
002200     GENERATE RPT.
002300     TERMINATE RPT.
002400     CLOSE RPT-FILE.
002500     STOP RUN.
