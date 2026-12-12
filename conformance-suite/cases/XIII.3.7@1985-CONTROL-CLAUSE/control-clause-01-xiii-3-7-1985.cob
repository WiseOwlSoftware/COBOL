      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf35_01
      *> rules: [1985-GR-XIII.3.7.4-1, 1985-GR-XIII.3.7.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.7.4 GR1 - FINAL is the highest control, the first
      *> data-name the major and the last the minor control;
      *> §1985:XIII.3.7.4 GR2 - the first GENERATE saves the control
      *> values, later ones test for a change of value, and the break
      *> is associated with the highest level changed. GR1 is pinned by
      *> the order of the heading (major to minor) and footing (minor
      *> to major) groups and by G2's break, which processes K2's
      *> groups only; GR2 by G1 (no break, values saved), G3 (no
      *> change, no break) and G4 (only K1 changed, yet both footings
      *> run: the break is at K1, the highest level changed). K1 K2
      *> hold Z+0 at INITIATE and are set to A+1 only after it, so G2's
      *> CF2 showing A+1 (not a K1-level break against Z+0) proves the
      *> save happens at the first GENERATE, not at INITIATE.
      *>
      *> Not pinned here: the comparison class of §1985:XIII.3.7.4 GR3
      *> (a negative zero in a numeric control is sensed as a break by
      *> the pinned build: reported as a defect lead, not witnessed).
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
       PROGRAM-ID. G85BF3501.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3501.txt".
           SELECT CHKR ASSIGN TO "g85bf3501.txt".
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
       END PROGRAM G85BF3501.
      *>--- test
      *> id: pb5774_control_index_data_item_85
      *> rules: [1985-GR-XIII.3.7.4-3, 1985-FMT-XIII.3.7.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5774. §1985:XIII.3.7.4 GR3b: "If the control data item is
      *> an index data item, the relation test is for the comparison of two
      *> index data items". The CONTROL clause below names an index data
      *> item, which this edition provides for: SET changes its value, so the
      *> second GENERATE breaks the control (the CONTROL FOOTING's BEFORE
      *> REPORTING procedure runs before the detail is printed) and TERMINATE
      *> breaks it again for the last detail. A compiler that compares the
      *> items as empty images sees no break and runs the procedure never.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5774A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5774A.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-IX USAGE INDEX.
       01 WS-N PIC 9 VALUE 1.
       01 WS-T.
          02 WS-E PIC 9 OCCURS 3 INDEXED BY TX.
       REPORT SECTION.
       RD R-1
           CONTROL IS WS-IX.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       01 CF-A TYPE CF WS-IX LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CFI".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING CF-A.
       D1P.
           DISPLAY "CF".
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT RPT.
           SET TX TO 1.
           SET WS-IX TO TX.
           INITIATE R-1.
           GENERATE DET-A.
           DISPLAY "G1".
           MOVE 2 TO WS-N.
           SET TX TO 2.
           SET WS-IX TO TX.
           GENERATE DET-A.
           DISPLAY "G2".
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB5774A.
      *>--- test
      *> id: g85_f29_01
      *> rules: [1985-SR-XIII.3.7.3-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.7.3 SR1 - "Data-name-1 must not be defined in
      *> the Report Section. Data-name-1 may be qualified." The rule
      *> grants a form: a control data item defined OUTSIDE the
      *> Report Section (here one in the File Section, one in the
      *> Working-Storage Section), each named in the CONTROL clause
      *> with a qualifier (OF a record-name, IN a group).
      *> Why each leg can fail: a compiler that refuses a qualified
      *> data-name-1, or one in the File Section, rejects legal
      *> source; one that resolves the qualified names to the wrong
      *> items, or drops a level, prints the wrong footing sequence.
      *> Derivation (§1985:XIII.3.7.4 GR1-GR2, §1985:XIII.4.3.4 GR6
      *> and §1985:XIII.3.20.4 GR10): F-KEY is the major control,
      *> W-KEY the minor. The USE procedure of each footing shows
      *> which footing ran and the sum counter before its reset.
      *>   GENERATE A/P amt 1, A/P amt 2 : no break      TW = 3
      *>   GENERATE A/Q amt 4 : minor break   -> "CFW 03", TW = 4
      *>   GENERATE B/Q amt 8 : major break   -> "CFW 04" then "CFF"
      *>   TERMINATE           : all footings -> "CFW 08" then "CFF"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2901.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "g85f2901.txt".
           SELECT WRK-F ASSIGN TO "g85f2901.wrk".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-F REPORT IS RPT.
       FD  WRK-F.
       01  WRK-REC.
           02  F-KEY       PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A.
           02  W-KEY       PIC X  VALUE "P".
           02  W-AMT       PIC 99 VALUE 0.
       01  WS-N            PIC 99 VALUE 0.
       01  WS-N-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROLS ARE F-KEY OF WRK-REC W-KEY IN WS-A.
       01  DE-G TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X  SOURCE F-KEY.
           02  COLUMN 3 PIC X  SOURCE W-KEY.
           02  COLUMN 5 PIC 99 SOURCE W-AMT.
       01  CF-W TYPE CF W-KEY LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFW".
           02  TW COLUMN 5 PIC 99 SUM W-AMT.
       01  CF-F TYPE CF F-KEY LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CFW SECTION.
           USE BEFORE REPORTING CF-W.
       D-CFW-P.
           MOVE TW TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "CFW " WS-N-E.
       D-CFF SECTION.
           USE BEFORE REPORTING CF-F.
       D-CFF-P.
           DISPLAY "CFF".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-F WRK-F.
           MOVE "A" TO F-KEY.
           INITIATE RPT.
           MOVE 1 TO W-AMT.
           GENERATE DE-G.
           MOVE 2 TO W-AMT.
           GENERATE DE-G.
           MOVE "Q" TO W-KEY.
           MOVE 4 TO W-AMT.
           GENERATE DE-G.
           MOVE "B" TO F-KEY.
           MOVE 8 TO W-AMT.
           GENERATE DE-G.
           TERMINATE RPT.
           CLOSE RPT-F WRK-F.
           EXIT PROGRAM.
       END PROGRAM G85F2901.
      *>--- test
      *> id: pb5573-control-clause-ref-mod-85
      *> rules: [1985-SR-XIII.3.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5573. §1985:XIII.3.7.3 SR1: "Data-name-1 may be qualified", and
      *> §1985:III.2 says a 'data-name' in a general format "must not be
      *> reference-modified, subscripted, or qualified unless specifically permitted by
      *> the rules of the format": no 1985 rule permits a reference-modified control
      *> name (ISO/IEC 1989:2002 13.16.15.2 SR4 adds it). The report has no control
      *> heading or footing, so the CONTROL clause alone writes WK (1:1). Expected:
      *> COBOL0900 at 85 at the CONTROL operand. Fails if the CONTROL clause's operand is
      *> not asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5573CC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO P5573CC.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WK PIC X(2) VALUE "AB".
       REPORT SECTION.
       RD  R-1 CONTROL IS WK (1:1).
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE WK.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5775-control-homonym-85
      *> rules: [1985-SR-XIII.3.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5775 (batch-9 code reads). §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK):
      *> "uniqueness must be established through a sequence of qualifiers
      *> which precludes any ambiguity of reference".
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
      *> id: pb5801_control_level66_85
      *> rules: [1985-SR-XIII.3.7.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5801. §1985:XIII.3.7.3 SR1: "Data-name-1 must not be
      *>   defined in the Report Section". RX is a level 66 entry in
      *>   Working-Storage that renames WS-KEY (§1985:VI.5.11.4 GR2: it
      *>   has "all of the data attributes of data-name-2"), so it is a
      *>   legal control; the TYPE clauses name the same control.
      *> DERIVATION. As pb5573_qualified_control_name_85: the USE BEFORE
      *>   REPORTING procedures display the control as each group is
      *>   presented, and §1985:XIII.3.20.4 GR13: "any references to
      *>   control data items in a USE procedure or SOURCE clause
      *>   associated with that control footing report group are supplied
      *>   with prior values". First GENERATE (WS-KEY 1): CH 1. Second
      *>   GENERATE (WS-KEY 2): a break, CF 1, then CH 2. TERMINATE: CF 2.
      *>   The break is seen on RX although only WS-KEY is moved: RX is
      *>   the storage of WS-KEY.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or the control is compared anywhere but WS-KEY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801CT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO P5801CT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT-ONE.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY          PIC 9 VALUE 1.
       66  RX RENAMES WS-KEY.
       01  RX-E PIC X.
       REPORT SECTION.
       RD  RPT-ONE CONTROLS ARE RX
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  CH-K TYPE CH RX LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHK".
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-K TYPE IS CONTROL FOOTING RX LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CH SECTION.
           USE BEFORE REPORTING CH-K.
       D1.
           MOVE RX TO RX-E
           DISPLAY "CH " RX-E.
       D-CF SECTION.
           USE BEFORE REPORTING CF-K.
       D2.
           MOVE RX TO RX-E
           DISPLAY "CF " RX-E.
       END DECLARATIVES.
       M SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-ONE.
           GENERATE G-DE.
           MOVE 2 TO WS-KEY.
           GENERATE G-DE.
           TERMINATE RPT-ONE.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5801CT.
      *>--- test
      *> id: pb5573_qualified_control_name_85
      *> rules: [1985-SR-XIII.3.7.3-1, 1985-FMT-XIII.3.20.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5573, PB5910. §1985:XIII.3.7.3 SR1: "Data-name-1 may be qualified".
      *>   WS-KEY is declared twice, so the CONTROL clause qualifies it (WS-KEY OF
      *>   WS-REC, the major control); WS-SUB, the minor control, is unique and the
      *>   TYPE clause names it plain. The printed TYPE clause (folio XIII-55) permits
      *>   no qualified operand (§1985:III.2; kb/Work PB5910), so at 1985 a control
      *>   whose name needs qualification has no heading or footing of its own; its
      *>   break is seen through the minor control's groups.
      *> DERIVATION. The USE BEFORE REPORTING procedures display both controls as each
      *>   group is presented.
      *>   GENERATE 1 (WS-KEY OF WS-REC 1, WS-SUB 1): the first GENERATE presents the
      *>   control headings: CH 1 1.
      *>   GENERATE 2, after MOVE 9 TO WS-KEY OF WS-OTHER: WS-KEY OF WS-OTHER is not a
      *>   control, so no break and no group.
      *>   GENERATE 3, after MOVE 2 TO WS-KEY OF WS-REC: a break at the major level.
      *>   §1985:XIII.3.20.4 GR6: "any control footing report group associated with
      *>   the highest level of the control break or more minor levels is presented",
      *>   so CF-S, whose USE procedure sees prior values (§1985:XIII.3.20.4 GR13a: "any
      *>   references to control data items in a USE procedure or SOURCE clause
      *>   associated with that control footing report group are supplied with prior
      *>   values"): CF 1 1. GR4: "any control heading report groups associated with
      *>   the highest control level of the break and lower levels are processed":
      *>   CH 2 1.
      *>   TERMINATE: GR6, "All control footing report groups are presented during the
      *>   execution of the TERMINATE statement": CF 2 1.
      *> Fails if a qualified CONTROL operand is refused at 85, or if the control is
      *>   resolved to WS-KEY OF WS-OTHER (a break at GENERATE 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5573QC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO P5573QC.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE REPORT IS RPT-ONE.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY          PIC 9 VALUE 1.
           02  WS-SUB          PIC 9 VALUE 1.
       01  WS-OTHER.
           02  WS-KEY          PIC 9 VALUE 7.
       01  WS-KEY-E1 PIC X.
       01  WS-SUB-E PIC X.
       REPORT SECTION.
       RD  RPT-ONE CONTROLS ARE WS-KEY OF WS-REC WS-SUB
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  CH-S TYPE CH WS-SUB LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHS".
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-S TYPE IS CONTROL FOOTING WS-SUB LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFS".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CH SECTION.
           USE BEFORE REPORTING CH-S.
       D1.
           MOVE WS-KEY OF WS-REC TO WS-KEY-E1
           MOVE WS-SUB TO WS-SUB-E
           DISPLAY "CH " WS-KEY-E1 " " WS-SUB-E.
       D-CF SECTION.
           USE BEFORE REPORTING CF-S.
       D2.
           MOVE WS-KEY OF WS-REC TO WS-KEY-E1
           MOVE WS-SUB TO WS-SUB-E
           DISPLAY "CF " WS-KEY-E1 " " WS-SUB-E.
       END DECLARATIVES.
       M SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-ONE.
           GENERATE G-DE.
           MOVE 9 TO WS-KEY OF WS-OTHER.
           GENERATE G-DE.
           MOVE 2 TO WS-KEY OF WS-REC.
           GENERATE G-DE.
           TERMINATE RPT-ONE.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5573QC.
      *>--- test
      *> id: pb5866-controls-renames-one-item-85
      *> rules: [1985-SR-XIII.3.7.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5866. §1985:XIII.3.7.3 SR2 (cite.py: OK): "Each
      *>   recurrence of data-name-1 must identify a different data item".
      *> R66 is a level 66 entry without THROUGH: §1985:VI.5.11.4 GR2
      *>   (cite.py: OK): "all of the data attributes of data-name-2
      *>   become the data attributes for data-name-1", so R66 identifies
      *>   the data item WS-B, and CONTROLS ARE WS-B R66 names one data
      *>   item twice, as CONTROLS ARE WS-B WS-B does: refused (COBOL1699).
      *> conformance:pb5866_controls_distinct_items_85 is the legal side:
      *>   a level 66 entry WITH THROUGH and a REDEFINES item are other
      *>   data items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5866RN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO P5866RN.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-A PIC X VALUE "A".
           05  WS-B PIC X VALUE "B".
       66  R66 RENAMES WS-B.
       REPORT SECTION.
       RD  RPT CONTROLS ARE WS-B R66.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5866_controls_distinct_items_85
      *> rules: [1985-SR-XIII.3.7.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5866. §1985:XIII.3.7.3 SR2 (cite.py: OK): "Each
      *>   recurrence of data-name-1 must identify a different data item".
      *> RT is a level 66 entry WITH THROUGH, a group of its own over WS-A
      *>   and WS-B; WS-E REDEFINES WS-B and has a description of its own.
      *>   RT, WS-B and WS-E are three different data items, so CONTROLS
      *>   ARE RT WS-B WS-E is legal (the refused side, a level 66 entry
      *>   without THROUGH, is pb5866-controls-renames-one-item-85).
      *> DERIVATION. RT is the major control, WS-E the minor. The first
      *>   GENERATE saves the control values (§1985:XIII.3.7.4 GR2). WS-B
      *>   then changes, so each of the three controls changes and the
      *>   break is at the highest level, RT. §1985:XIII.3.20.4 GR10:
      *>   "produces the control footing report groups beginning at the
      *>   minor level", so CF WS-E, then CF RT: "CFE", then "CFR".
      *>   TERMINATE (§1985:XIII.4.7.4 GR1) produces "all the control
      *>   footing report groups beginning with the minor control footing
      *>   report group": "CFE", then "CFR". The USE procedures name no
      *>   control data (§1985:XIII.3.20.3 SR5 forbids a renaming or a
      *>   redefinition of part of a control data item there).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5866DI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO P5866DI.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-A PIC X VALUE "1".
           05  WS-B PIC X VALUE "X".
           05  WS-E REDEFINES WS-B PIC X.
       66  RT RENAMES WS-A THRU WS-B.
       REPORT SECTION.
       RD  RPT CONTROLS ARE RT WS-B WS-E
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-E TYPE IS CONTROL FOOTING WS-E LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFE".
       01  CF-R TYPE IS CONTROL FOOTING RT LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFR".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CE SECTION.
           USE BEFORE REPORTING CF-E.
       D1.
           DISPLAY "CFE".
       D-CR SECTION.
           USE BEFORE REPORTING CF-R.
       D2.
           DISPLAY "CFR".
       END DECLARATIVES.
       M SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE G-DE.
           MOVE "Y" TO WS-B.
           GENERATE G-DE.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5866DI.
