      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c34_type_group_hierarchy
      *> rules: [GR-13.18.57.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.57.4 GR2 — a group TYPE subject below level 1
      *>   keeps the
      *> type's names, descriptions and hierarchy, levels adjusted
      *>   (past 49)
      *> "If type-name-1 describes a group item: a) the subject of the
      *>   entry is
      *> a group whose subordinate elements have the same names,
      *>   descriptions,
      *> and hierarchy as the subordinate elements of type-name-1, b)
      *>   the
      *> level-numbers of items subordinate to that group are
      *>   adjusted, if
      *> necessary, to preserve the hierarchy of type-name-1, c)
      *>   level-numbers
      *> in the resulting hierarchy may exceed 49, d) the subject of
      *>   the entry
      *> is aligned as though it were a level 1 item."
      *> cite.py --check 13.18.57.4 "the subject of the entry is a
      *>   group whose
      *>   subordinate elements have the same names, descriptions, and
      *>     hierarchy
      *>   as the subordinate elements of type-name-1" -> OK
      *>     §2023:13.18.57.4 GR2a
      *> cite.py --check 13.18.57.4 "the level-numbers of items
      *>   subordinate to
      *>   that group are adjusted, if necessary, to preserve the
      *>     hierarchy of
      *>   type-name-1" -> OK §2023:13.18.57.4 GR2b
      *> cite.py --check 13.18.57.4 "level-numbers in the resulting
      *>   hierarchy
      *>   may exceed 49" -> OK §2023:13.18.57.4 GR2c
      *> cite.py --check 13.18.57.4 "the subject of the entry is
      *>   aligned as
      *>   though it were a level 1 item" -> OK §2023:13.18.57.4 GR2d
      *> T's members are written at 05/10. X is a level-49 subject, so
      *>   its
      *> members must sit at levels > 49 (b, c); P is a level-05
      *>   subject with a
      *> level-05 sibling Q, so its 05/10 members must be pushed below
      *>   05 or
      *> they would become siblings of P and Q (b). d) is observable
      *>   through bit alignment (kb/Work PB1569): §2023:8.5.1.6.3 —
      *>   "Alignment of elementary bit data items of level 1 or
      *>   level 77 and a level 1 bit group are at the first bit of
      *>   a byte" (cite.py --check 8.5.1.6.3 -> OK), where a bit
      *>   group after a same-level bit item would otherwise go at
      *>   the next bit. So a level-05 subject of the bit-group type
      *>   BT after the level-05 bit item F starts a fresh byte (d).
      *> DERIVATION (T = A X(2), B{ C X(3), D 9(2) OCCURS 2 } = 9
      *>   characters):
      *>  X after A="AA", C="CCC", D(1)=12, D(2)=34     -> X=[AACCC1234]
      *>  LENGTH OF X = 2 + 3 + 2*2 = 9 (a)              -> LX=09
      *>  D OF B OF X (2) is addressable by the type's own names (a)
      *>    -> D2=34
      *>  B OF X := "XXXXXXX" (7): B holds C and D only, A untouched
      *>                                                 ->
      *>                                                   X=[AAXXXXXXX]
      *>  REC2 = P(9) + Q(2); P := ALL "P" leaves Q      ->
      *>    R2=[PPPPPPPPPQQ]
      *>  LENGTH OF REC2 = 9 + 2: P's members did not become level-05
      *>  siblings of Q                                  -> LR2=11
      *>  REC3 = F(1) | filler(7) | S{B1 B2}(2) | filler(6) = 2 bytes,
      *>  not the 1 byte F and S would share if S were placed in
      *>  line (d)                                       -> BLR3=02
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  A           PIC X(2).
           05  B.
               10  C       PIC X(3).
               10  D       PIC 9(2) OCCURS 2.
       01  REC.
           49  X TYPE T.
       01  REC2.
           05  P TYPE T.
           05  Q           PIC X(2) VALUE "QQ".
       01  BT TYPEDEF GROUP-USAGE BIT.
           05  B1          PIC 1 USAGE BIT.
           05  B2          PIC 1 USAGE BIT.
       01  REC3.
           05  F           PIC 1 USAGE BIT.
           05  S TYPE BT.
       01  WS-N            PIC 99.
       PROCEDURE DIVISION.
           MOVE "AA" TO A OF X.
           MOVE "CCC" TO C OF X.
           MOVE 12 TO D OF X (1).
           MOVE 34 TO D OF X (2).
           DISPLAY "X=[" X "]".
           MOVE FUNCTION LENGTH (X) TO WS-N.
           DISPLAY "LX=" WS-N.
           DISPLAY "D2=" D OF B OF X (2).
           MOVE "XXXXXXX" TO B OF X.
           DISPLAY "X=[" X "]".
           MOVE ALL "P" TO P.
           DISPLAY "R2=[" REC2 "]".
           MOVE FUNCTION LENGTH (REC2) TO WS-N.
           DISPLAY "LR2=" WS-N.
           MOVE FUNCTION BYTE-LENGTH (REC3) TO WS-N.
           DISPLAY "BLR3=" WS-N.
           GOBACK.
       END PROGRAM L1C34E.
      *>--- test
      *> id: l1c34_type_subject_based
      *> rules: [GR-13.18.57.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.57.4 GR4 — the TYPE subject's own BASED clause
      *>   applies
      *> "If a BASED clause is specified in the data description of
      *>   the subject
      *> of the entry, that BASED clause applies and any BASED clause
      *>   specified
      *> in the description of type-name-1 is ignored for this entry."
      *> cite.py --check 13.18.57.4 "that BASED clause applies and any
      *>   BASED
      *>   clause specified in the description of type-name-1 is
      *>     ignored for
      *>   this entry" -> OK §2023:13.18.57.4 GR4 (General rules)
      *> T and TG are NOT based; V and VG write BASED beside TYPE.
      *>   Under GR4 the
      *> subject's BASED applies, so V and VG are based items with no
      *>   storage
      *> of their own: after SET ADDRESS OF they ARE the storage of Y.
      *>   An
      *> implementation that let the type description decide (dropping
      *>   the
      *> subject's BASED) would give V its own storage, and a MOVE to
      *>   V would
      *> leave Y unchanged. (The "ignored" half has no divergent
      *>   observable
      *> when the subject is based either way, so only "applies" is
      *>   pinned.)
      *> DERIVATION:
      *>  V addresses Y (VALUE "HELLO")                  -> V=[HELLO]
      *>  MOVE "WORLD" TO V writes Y's storage           -> Y=[WORLD]
      *>  VG (G1 X(2), G2 X(3)) addresses Y too: G2 = Y(3:3) -> G2=[RLD]
      *>  MOVE "AB" TO G1 OF VG writes Y(1:2)             -> Y=[ABRLD]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(5).
       01  TG TYPEDEF.
           05  G1          PIC X(2).
           05  G2          PIC X(3).
       01  V TYPE T BASED.
       01  VG TYPE TG BASED.
       01  Y               PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           SET ADDRESS OF V TO ADDRESS OF Y.
           DISPLAY "V=[" V "]".
           MOVE "WORLD" TO V.
           DISPLAY "Y=[" Y "]".
           SET ADDRESS OF VG TO ADDRESS OF Y.
           DISPLAY "G2=[" G2 OF VG "]".
           MOVE "AB" TO G1 OF VG.
           DISPLAY "Y=[" Y "]".
           GOBACK.
       END PROGRAM L1C34F.
      *>--- test
      *> id: l1c34-type-same-as-ancestor
      *> rules: [SR-13.18.57.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.57.3 SR1 — a SAME AS in type-name-1 naming a group
      *>   above
      *> the TYPE subject.
      *> "The description of any data item subordinate to type-name-1
      *>   shall not
      *> contain a SAME AS clause that references the subject of this
      *>   entry or
      *> any group item to which this entry is subordinate."
      *> cite.py --check 13.18.57.3 "shall not contain a SAME AS
      *>   clause that
      *>   references the subject of this entry or any group item to
      *>     which this
      *>   entry is subordinate" -> OK §2023:13.18.57.3 SR1 (Syntax rules)
      *> The subject of "10 R-X TYPE T" is subordinate to R-G and to
      *>   REC. T-B,
      *> subordinate to type-name-1 (T), says SAME AS REC -- a group
      *>   item to
      *> which the entry is subordinate (two levels up), the second
      *>   branch of
      *> SR1. Otherwise legal: REC is a level-1 group (§2023:13.18.49.3
      *>   SR7) and T-B
      *> is not written inside REC, so only the TYPE-side rule applies.
      *> Expected: rejected with the SAME AS cycle diagnostic
      *>   (COBOL1557).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  T-A PIC X(2).
           05  T-B SAME AS REC.
       01  REC.
           05  R-G.
               10  R-X TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: l1c34-type-same-as-subject
      *> rules: [SR-13.18.57.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.57.3 SR1 — a SAME AS in type-name-1 naming the
      *>   TYPE subject
      *> "The description of any data item subordinate to type-name-1
      *>   shall not
      *> contain a SAME AS clause that references the subject of this
      *>   entry or
      *> any group item to which this entry is subordinate."
      *> cite.py --check 13.18.57.3 "shall not contain a SAME AS
      *>   clause that
      *>   references the subject of this entry or any group item to
      *>     which this
      *>   entry is subordinate" -> OK §2023:13.18.57.3 SR1 (Syntax rules)
      *> T-B is subordinate to type-name-1 (T) and its SAME AS names
      *>   Y, the
      *> SUBJECT of the entry "01 Y TYPE T" -- the first branch of
      *>   SR1. Nothing
      *> else is illegal: SAME AS names a level-1 item (§2023:13.18.49.3
      *>   SR7), and T-B
      *> is not itself subordinate to Y in the source, so §2023:13.18.49.3
      *>   SR3 read on
      *> the written entry does not apply; only the TYPE-side rule
      *>   catches it.
      *> Expected: rejected with the SAME AS cycle diagnostic
      *>   (COBOL1557).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  T-A PIC X(4).
           05  T-B SAME AS Y.
       01  Y TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: pb205-type-control-operand-other-slice
      *> rules: [SR-13.18.57.3-10]
      *> portable: unverified
      *>---
      *> ISO 13.18.57.3 SR10: "Data-name-1 and data-name-2 may be qualified and
      *> reference-modified. If data-name-1 or data-name-2 is reference-modified,
      *> leftmost-position and length shall be integer literals. Each
      *> data-name-1, data-name-2, and FINAL, if specified, shall be the same as
      *> one of the operands of the CONTROL clause of the corresponding report
      *> description entry." CX(4:3) is not the same operand as CX(1:3).
      *> MEASURED BEFORE kb/Work PB205: accepted - the TYPE operand kept only its
      *> base word and the CONTROL operand had lost its ref-mod, so the footing
      *> matched control level 0 by NAME and printed at the wrong level.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB205N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb205n5.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX     PIC X(6) VALUE SPACES.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1 CONTROL IS CX(1:3).
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       01 TYPE CF CX(4:3) LINE PLUS 1.
          02 COLUMN 1 PIC 999 SUM WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb5116-control-heading-without-operand-at-85
      *> rules: [SR-13.18.57.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5116 - the edition half of pb5116_control_operand_forms_2002. §1985:XIII.3.9.2 Format 1 (printed
      *> folio XIII-20) braces the operand: {CONTROL HEADING | CH} {data-name-1 | FINAL}. Expected: COBOL0900 at 85
      *> on the TYPE CONTROL HEADING with no operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5116NCO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PB5116NCO.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE REPORT IS RPT-ONE.
       WORKING-STORAGE SECTION.
       01  WS-KEY              PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT-ONE CONTROL IS WS-KEY
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  G-CH TYPE CONTROL HEADING LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CH".
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-ONE.
           GENERATE G-DE.
           TERMINATE RPT-ONE.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5116_control_operand_forms_2002
      *> rules: [SR-13.18.57.3-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5116 - the 2002 forms of the TYPE clause's control operand: omitted (§2023:13.18.57.3 SR11,
      *> "Following CONTROL HEADING or CONTROL FOOTING, data-name-1, data-name-2, or FINAL may be omitted only if the
      *> CONTROL clause in the corresponding report description entry contains exactly one operand") and written
      *> after the optional word FOR. The CONTROL clause has one operand, WS-KEY, so both name it; the report runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5116CO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PB5116CO.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE REPORT IS RPT-ONE.
       WORKING-STORAGE SECTION.
       01  WS-KEY              PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT-ONE CONTROL IS WS-KEY
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  G-CH TYPE CONTROL HEADING LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CH".
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  G-CF TYPE CF FOR WS-KEY LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-ONE.
           GENERATE G-DE.
           MOVE 2 TO WS-KEY.
           GENERATE G-DE.
           TERMINATE RPT-ONE.
           CLOSE PRT-FILE.
           DISPLAY "REPORT DONE".
           GOBACK.
       END PROGRAM PB5116CO.
      *>--- test
      *> id: pb1299_report_group_census_legal
      *> rules: [SR-13.18.57.3-13, SR-13.18.57.3-14, SR-13.18.57.3-15]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1299 - the LEGAL side of ISO 13.18.57.3 SR13, SR14 and SR15: each of REPORT HEADING, PAGE HEADING, PAGE FOOTING
      *> and REPORT FOOTING written ONCE, one CONTROL HEADING and one CONTROL FOOTING for each of two controls (FINAL and WS-K),
      *> and the body groups (DETAIL, CONTROL HEADING, CONTROL FOOTING) of SR15.   cite.py: OK  13.18.57.3 13), 14), 15)
      *> conformance:negative/pb1299-* are the refused side. Nothing here is newer than COBOL-85.
      *> DERIVATION. Every group's first line is absolute, so the printed line numbers are the LINE integers: RH 1, PH 2, the two
      *> control headings 4 and 5 (the first GENERATE starts every control, 13.18.57.4 GR6), the detail 6, then at TERMINATE the
      *> control footings minor-first, WS-K 7 and FINAL 8 (13.18.57.4 GR6), the page footing 19 and the report footing 20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1299P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1299P.TXT".
           SELECT CHK ASSIGN TO "PB1299P.TXT".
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
       01  WS-K PIC 9 VALUE 1.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-K PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3 FOOTING 18.
       01  RH1 TYPE RH LINE 1.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH1 TYPE PH LINE 2.
           03  COLUMN 1 PIC X(2) VALUE "PH".
       01  CHF TYPE CH FINAL LINE 4.
           03  COLUMN 1 PIC X(2) VALUE "HF".
       01  CHK TYPE CH WS-K LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "HK".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "D1".
       01  CFK TYPE CF WS-K LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "FK".
       01  CFF TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "FF".
       01  PF1 TYPE PF LINE 19.
           03  COLUMN 1 PIC X(2) VALUE "PF".
       01  RF1 TYPE RF LINE 20.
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
           EXIT PROGRAM.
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
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1299P.
      *>--- test
      *> id: pb1299_report_summary_control_footing_only
      *> rules: [SR-13.18.57.3-15, 1985-GR-III.2-p18, 1985-SR-XIII.3.20.3-7]
      *> accept: [85]
      *>---
      *> kb/Work PB1299 - ISO 13.18.57.3 SR15 is met by ANY body group, and SR16 ('If no GENERATE data-name statements are specified in the
      *> procedure division, the report description need not contain a DETAIL') leaves a report of one CONTROL FOOTING legal: a summary
      *> report, driven by GENERATE report-name.   cite.py: OK  13.18.57.3 15), 16)   Nothing here is newer than COBOL-85.
      *> DERIVATION. GENERATE R1 on a report with no detail processes the control footings; TERMINATE prints the FINAL control footing
      *> once on its absolute line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1299S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1299S.TXT".
           SELECT CHK ASSIGN TO "PB1299S.TXT".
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
       01  WS-K PIC 9 VALUE 1.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL PAGE LIMIT IS 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  CFF TYPE CF FINAL LINE 3.
           03  COLUMN 1 PIC X(2) VALUE "FF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE R1.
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
           EXIT PROGRAM.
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
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1299S.
      *>--- test
      *> id: l1c34_report_without_detail
      *> rules: [SR-13.18.57.3-16]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.57.3 SR16 — no GENERATE data-name, so no DETAIL is
      *>   needed
      *> "If no GENERATE data-name statements are specified in the
      *>   procedure
      *> division, the report description need not contain a DETAIL."
      *> cite.py --check 13.18.57.3 "If no GENERATE data-name
      *>   statements are
      *>   specified in the procedure division, the report description
      *>     need not
      *>   contain a DETAIL" -> OK §2023:13.18.57.3 SR16 (Syntax rules)
      *> R-ND has one body group (§2023:13.18.57.3 SR15), a CONTROL
      *>   FOOTING, and no
      *> DETAIL; the procedure division has only GENERATE report-name
      *>   (summary
      *> reporting, §2023:14.9.16.4 GR2). The program is therefore LEGAL
      *>   and must
      *> compile and run; an implementation demanding a DETAIL rejects
      *>   it.
      *> cite.py --check 13.18.57.3 "Each report description shall
      *>   include at
      *>   least one body group" -> OK §2023:13.18.57.3 SR15 (Syntax rules)
      *> cite.py --check 13.18.57.4 "when the TERMINATE statement is
      *>   executed
      *>   for the report, provided that at least one GENERATE
      *>     statement has
      *>   been executed" -> OK §2023:13.18.57.4 GR6e 2.
      *> DERIVATION: a USE BEFORE REPORTING procedure DISPLAYs "CF" at
      *>   each
      *> presentation of the footing.
      *>  GENERATE #1 (K=1): first GENERATE, no break, no footing   ->
      *>    (none)
      *>  GENERATE #2 (K=2): control break, CF printed (GR6 e) 1.)  ->
      *>    CF
      *>  TERMINATE: a GENERATE was executed, CF printed (GR6 e) 2.)
      *>    -> CF
      *>  then DISPLAY "END"
      *>    -> END
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1C34D.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-ND.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-ND CONTROL IS WS-K.
       01  G-CF TYPE CONTROL FOOTING WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "FFF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-CF SECTION.
           USE BEFORE REPORTING G-CF.
       P-CF.
           DISPLAY "CF".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-ND.
           GENERATE R-ND.
           MOVE 2 TO WS-K.
           GENERATE R-ND.
           TERMINATE R-ND.
           CLOSE RPT.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM L1C34D.
      *>--- test
      *> id: l1c34_report_type_abbreviations
      *> rules: [SR-13.18.57.3-9]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.57.3 SR9 — RH/PH/CH/DE/CF/PF/RF abbreviate the
      *>   seven types
      *> "RH is an abbreviation for REPORT HEADING. PH is an
      *>   abbreviation for
      *> PAGE HEADING. CH is an abbreviation for CONTROL HEADING. DE
      *>   is an
      *> abbreviation for DETAIL. CF is an abbreviation for CONTROL
      *>   FOOTING.
      *> PF is an abbreviation for PAGE FOOTING. RF is an abbreviation
      *>   for
      *> REPORT FOOTING."
      *> cite.py --check 13.18.57.3 "RH is an abbreviation for REPORT
      *>   HEADING"
      *>   -> OK §2023:13.18.57.3 SR9 (Syntax rules)
      *> cite.py --check 13.18.57.3 "CF is an abbreviation for CONTROL
      *>   FOOTING"
      *>   -> OK §2023:13.18.57.3 SR9 (Syntax rules)
      *> Every report group below is typed ONLY by its abbreviation,
      *>   so the
      *> program is legal only if each abbreviation is accepted, and
      *>   the ORDER
      *> in which the groups are presented is fixed by §2023:13.18.57.4 GR6
      *>   for the
      *> FULL type each abbreviation stands for. A USE BEFORE REPORTING
      *> procedure per group (§2023:14.9.49.3 SR9) DISPLAYs the group's
      *>   name at each
      *> presentation, so an abbreviation mapped to the wrong type (CH
      *>   read as
      *> CF, PF as PH, ...) reorders or drops lines.
      *> cite.py --check 13.18.57.4 "The report heading, if defined,
      *>   is printed
      *>   as the first report group in the report" -> OK §2023:13.18.57.4
      *>     6) a)
      *> cite.py --check 13.18.57.4 "in order of controls from the
      *>   lowest up to
      *>   the level of the control break" -> OK §2023:13.18.57.4 GR6e 1.
      *> cite.py --check 13.18.57.4 "the page footing on the last page
      *>   is
      *>   immediately followed by the report footing" -> OK
      *>     §2023:13.18.57.4 GR6f 2.
      *>   (cite.py labels this unnumbered sentence as item f) 2.; it
      *>     is the
      *>   closing sentence of GR6 f) - a known list-item mislabel,
      *>     PB1554.)
      *> DERIVATION (WS-K is the one control; DE is generated with K=1
      *>   then K=2):
      *>  GENERATE #1 (first after INITIATE): RH first (GR6 a); PH
      *>    immediately
      *>   before the first body group (GR6 b); CH on the first GENERATE
      *>   (GR6 c 1.); then the DETAIL (GR6 d)       -> RH, PH, CH, DE
      *>  GENERATE #2: K changed, a control break: CF before any CH/DE
      *>   (GR6 e 1.), then CH (GR6 c 2.), then DE    -> CF, CH, DE
      *>  TERMINATE: CF (GR6 e 2.); the page footing is the last group
      *>    on the
      *>   page (GR6 f) and is immediately followed by the report
      *>     footing, the
      *>   very last group (GR6 f, g)                  -> CF, PF, RF
      *> Nothing is printed on a second page: 10 lines fit lines 1-26
      *>   of page 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "L1C34C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-AB.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R-AB CONTROL IS WS-K
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  G-RH TYPE RH LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  G-PH TYPE PH LINE 3.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  G-CH TYPE CH WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CH".
       01  G-DE TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  G-CF TYPE CF WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       01  G-PF TYPE PF LINE 25.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       01  G-RF TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-RH SECTION.
           USE BEFORE REPORTING G-RH.
       P-RH.
           DISPLAY "RH".
       S-PH SECTION.
           USE BEFORE REPORTING G-PH.
       P-PH.
           DISPLAY "PH".
       S-CH SECTION.
           USE BEFORE REPORTING G-CH.
       P-CH.
           DISPLAY "CH".
       S-DE SECTION.
           USE BEFORE REPORTING G-DE.
       P-DE.
           DISPLAY "DE".
       S-CF SECTION.
           USE BEFORE REPORTING G-CF.
       P-CF.
           DISPLAY "CF".
       S-PF SECTION.
           USE BEFORE REPORTING G-PF.
       P-PF.
           DISPLAY "PF".
       S-RF SECTION.
           USE BEFORE REPORTING G-RF.
       P-RF.
           DISPLAY "RF".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-AB.
           GENERATE G-DE.
           MOVE 2 TO WS-K.
           GENERATE G-DE.
           TERMINATE R-AB.
           CLOSE RPT.
           EXIT PROGRAM.
       END PROGRAM L1C34C.
