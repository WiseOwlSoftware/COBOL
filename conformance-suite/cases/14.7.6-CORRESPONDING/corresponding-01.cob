      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb229_corresponding_filler_group_rule4
      *> rules: [GR-14.7.6-1, GR-14.7.6-4, GR-14.7.6-5, GR-14.9.2.4-5, 1985-GR-VI.6.4.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB229 - ISO 14.7.6 rules 1, 4 and 5 for ADD, SUBTRACT
      *>   and MOVE CORRESPONDING, derived from the rules, not a run.
      *> cite.py --check 14.7.6 "are not implicitly or explicitly
      *>   described with the keyword FILLER and have the same
      *>   data-name and the same qualifiers, if any, up to, but not
      *>   including, D1 and D2" -> OK 14.7.6 1)
      *> cite.py --check 8.4.2.2.1 "Qualification is the specification
      *>   of superordinate names from the hierarchy to which a
      *>   user-defined name belongs. The superordinate names are
      *>   called qualifiers." -> OK 8.4.2.2.1
      *> cite.py --check 13.18.20.4 "Under no circumstances shall a
      *>   FILLER item be referred to explicitly." -> OK 13.18.20.4 1)
      *> cite.py --check 14.7.6 "Neither data item contains an OCCURS,
      *>   REDEFINES, or RENAMES clause" -> OK 14.7.6 4)
      *> cite.py --check 14.7.6 "Neither data item is subordinate to a
      *>   group item that is subordinate to D1 or D2 when the group
      *>   item contains an OCCURS or REDEFINES clause" -> OK 14.7.6 5)
      *> RULE 1 excludes an item DESCRIBED with FILLER. An item UNDER a
      *> FILLER group is not one, and a FILLER group has no name, so it
      *> is no qualifier: F1 and F2 (under one and two FILLER levels)
      *> have no qualifier up to G1, as F1 and F2 have none up to G2;
      *> P1 has the one qualifier PG on both sides. All three pair
      *> (docs/CONFORMANCE.md 3 D-CORRFILLER). Every leg can fail:
      *>   K    plain on both sides           -> pair (control)
      *>   TA   G1's TA has OCCURS 2          -> rule 4, no pair
      *>   TB   G2's TB has OCCURS 2          -> rule 4, no pair
      *>   RA   G1's RA has REDEFINES         -> rule 4, no pair
      *>   F1   G1: under a FILLER group      -> pair
      *>   F2   under FILLER groups both sides -> pair
      *>   P1   PG.FILLER.P1 / PG.P1          -> pair
      *>   X1   under a FILLER OCCURS 2 group -> rule 5, no pair
      *>   X2   under a FILLER REDEFINES group -> rule 5, no pair
      *> Start: every G1 item 1, every G2 item 10.
      *>   ADD CORRESPONDING G1 TO G2: K F1 F2 P1 = 10 + 1 = 11, the
      *>     rest stay 10.
      *>   SUBTRACT CORRESPONDING G1 FROM G2: the same four, 11 - 1 = 10.
      *>   Every G1 item 7, MOVE CORRESPONDING G1 TO G2: the same four
      *>     become 7 (rule 2: a numeric to numeric move is valid).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB229FILLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 K PIC 9(3).
          05 TA PIC 9(3) OCCURS 2.
          05 TB PIC 9(3).
          05 RB PIC 9(3).
          05 RA REDEFINES RB PIC 9(3).
          05 FILLER.
             10 F1 PIC 9(3).
             10 FILLER.
                15 F2 PIC 9(3).
          05 PG.
             10 FILLER.
                15 P1 PIC 9(3).
          05 FILLER OCCURS 2.
             10 X1 PIC 9(3).
          05 XB PIC 9(3).
          05 FILLER REDEFINES XB.
             10 X2 PIC 9(3).
          05 FILLER PIC 9(3).
       01 G2.
          05 K PIC 9(3).
          05 TA PIC 9(3).
          05 TB PIC 9(3) OCCURS 2.
          05 RA PIC 9(3).
          05 F1 PIC 9(3).
          05 FILLER.
             10 F2 PIC 9(3).
          05 PG.
             10 P1 PIC 9(3).
          05 X1 PIC 9(3).
          05 X2 PIC 9(3).
       01 V PIC 9(3).
       01  K-E1 PIC ZZ9.
       01  TA-E1 PIC ZZ9.
       01  TB-E1 PIC ZZ9.
       01  TB-E2 PIC ZZ9.
       01  RA-E1 PIC ZZ9.
       01  F1-E1 PIC ZZ9.
       01  F2-E1 PIC ZZ9.
       01  P1-E1 PIC ZZ9.
       01  X1-E1 PIC ZZ9.
       01  X2-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO V.
           PERFORM SET-G1.
           MOVE 10 TO K OF G2 TA OF G2 TB OF G2 (1) TB OF G2 (2)
                      RA OF G2 F1 OF G2 F2 OF G2 P1 OF G2
                      X1 OF G2 X2 OF G2.
           ADD CORRESPONDING G1 TO G2.
           PERFORM SHOW.
           SUBTRACT CORRESPONDING G1 FROM G2.
           PERFORM SHOW.
           MOVE 7 TO V.
           PERFORM SET-G1.
           MOVE CORRESPONDING G1 TO G2.
           PERFORM SHOW.
           EXIT PROGRAM.
       SET-G1.
           MOVE V TO K OF G1 TA OF G1 (1) TA OF G1 (2) TB OF G1
                     RB OF G1 F1 OF G1 F2 OF G1 P1 OF G1
                     X1 OF G1 (1) X1 OF G1 (2) X2 OF G1.
       SHOW.
           MOVE K OF G2 TO K-E1
           MOVE TA OF G2 TO TA-E1
           MOVE TB OF G2 (1) TO TB-E1
           MOVE TB OF G2 (2) TO TB-E2
           MOVE RA OF G2 TO RA-E1
           MOVE F1 OF G2 TO F1-E1
           MOVE F2 OF G2 TO F2-E1
           MOVE P1 OF G2 TO P1-E1
           MOVE X1 OF G2 TO X1-E1
           MOVE X2 OF G2 TO X2-E1
           DISPLAY "K=" K-E1 " TA=" TA-E1
                   " TB=" TB-E1 "," TB-E2
                   " RA=" RA-E1 " F1=" F1-E1 " F2=" F2-E1
                   " P1=" P1-E1 " X1=" X1-E1 " X2=" X2-E1.
       END PROGRAM PB229FILLER.
      *>--- test
      *> id: pb966_move_corresponding_through_alias
      *> rules: [GR-14.7.6-1, SR-14.9.25.3-12]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB966 - MOVE CORRESPONDING THROUGH A LEVEL-66 ALIAS.
      *>
      *> 14.9.25.3 SR12: "Identifier-3 and identifier-4 shall specify group data items and shall not be
      *> reference-modified." 13.18.45.4 GR2: "When the THROUGH phrase is specified, data-name-1 defines
      *> an alphanumeric group item that includes all elementary items starting with data-name-2 ... or
      *> the first elementary item in data-name-2 (if data-name-2 is a group item), and concluding with
      *> data-name-3". So a THROUGH alias IS a group data item and SR12 admits it on either side; this
      *> program used to be refused COBOL1757 "described with level-number 66, so it is not a group
      *> data item". SR12 names no level number (ADD/SUBTRACT SR6 do; they still refuse it).
      *> COBOL-85 is not accepted: its §1985:VI.6.4.3 GR3 forbids level-number 66 in the description
      *> of D1 and D2 for all three CORRESPONDING statements (kb/Work PB5105;
      *> conformance-suite/cases/VI.6.4@1985-COMMON-OPTIONS-AND-RULES-FOR-STATEMENTS/1985-GR-VI_6_4_3-3.cob).
      *>
      *> DETERMINATION (docs/CONFORMANCE.md section 7): 14.7.6 rule 1 pairs items with "the same data-name
      *> and the same qualifiers, if any, up to, but not including, D1 and D2". An alias includes the
      *> ELEMENTARY items GR2 names and no groups, so each included item stands directly in the alias
      *> with no qualifier between: it corresponds by name with a first-level item of the other operand.
      *> Rules 4 and 5 still exclude an included item under a REDEFINES or OCCURS entry inside the window;
      *> rule 6 excludes a name the alias includes twice.
      *>
      *> EXPECTED VALUES, DERIVED (DST is reset to all "*" before each MOVE):
      *>   L1 - MOVE CORRESPONDING SALIAS (SG THROUGH S3) TO DST. Included: S1 N1 S2 DUP DUP S5 SR S3.
      *>        S1 "ABC"; N1 123 into 9(5) = "00123" (14.9.25.4 numeric move); S2 "DEF"; DUP is
      *>        included twice - rule 6, no pair, "*" kept; S5 lies under SRR REDEFINES SR inside the
      *>        window - rule 5, "**" kept; SR "RR"; S3 "GHI". S0 is outside the window ("**" kept) and
      *>        DST's SG is not matched because GR2 includes no group ("******" kept).
      *>   L2 - MOVE CORRESPONDING R2 TO TALIAS (T1 THRU T2): the alias is the RECEIVER. Its members are
      *>        T1, S2, S3 (T2's elementary items, unqualified). R2's S2 and S3 correspond; T1 has no
      *>        namesake and keeps "aaa". TGT = "aaa222333".
      *>   L3 - MOVE CORRESPONDING GALIAS TO DST, GALIAS RENAMES SG without THROUGH: 13.18.45.4 GR1
      *>        gives it SG's attributes, so it is SG's group and its S1 and N1 correspond.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB966MCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 S0 PIC X(2) VALUE "ZZ".
          05 SG.
             10 S1 PIC X(3) VALUE "ABC".
             10 N1 PIC 9(3) VALUE 123.
          05 S2 PIC X(3) VALUE "DEF".
          05 SH.
             10 DUP PIC X VALUE "1".
          05 SI.
             10 DUP PIC X VALUE "2".
          05 SR PIC X(2) VALUE "RR".
          05 SRR REDEFINES SR.
             10 S5 PIC X(2).
          05 S3 PIC X(3) VALUE "GHI".
       66 SALIAS RENAMES SG OF SRC THROUGH S3 OF SRC.
       66 GALIAS RENAMES SG OF SRC.
       01 DST.
          05 S0 PIC X(2).
          05 S1 PIC X(3).
          05 N1 PIC 9(5).
          05 S2 PIC X(3).
          05 DUP PIC X.
          05 S5 PIC X(2).
          05 SR PIC X(2).
          05 S3 PIC X(3).
          05 SG PIC X(6).
       01 R2.
          05 S1 PIC X(3) VALUE "111".
          05 S2 PIC X(3) VALUE "222".
          05 S3 PIC X(3) VALUE "333".
       01 TGT.
          05 T1 PIC X(3) VALUE "aaa".
          05 T2.
             10 S2 PIC X(3) VALUE "bbb".
             10 S3 PIC X(3) VALUE "ccc".
       66 TALIAS RENAMES T1 THRU T2.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE ALL "*" TO DST
           MOVE CORRESPONDING SALIAS TO DST
           DISPLAY "L1 [" DST "]"
           MOVE CORRESPONDING R2 TO TALIAS
           DISPLAY "L2 [" TGT "]"
           MOVE ALL "*" TO DST
           MOVE CORRESPONDING GALIAS TO DST
           DISPLAY "L3 [" DST "]"
           GOBACK.
       END PROGRAM PB966MCA.
      *>--- test
      *> id: pb391_corresponding_rule2_table16_85
      *> rules: [GR-14.7.6-2, SR-14.9.25.3-13, GR-14.9.25.4-11, 1985-GR-VI.6.4.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB391. ISO 1989:2023 14.7.6 rule 2: "In a MOVE statement, at least one of the data items is
      *> an elementary data item and the resulting move is valid according to the rules for the MOVE
      *> statement." The MOVE rules' category half is 14.9.25.3 SR10, table 16, and a pair whose move is
      *> INVALID simply DOES NOT CORRESPOND - a silent non-selection, never a diagnostic - so the receiving
      *> item keeps the content it had before the statement.
      *> Every cell below is read from table 16 AS PRINTED (specs/ISO_COBOL_2023.md, 14.9.25.3):
      *>   Numeric/Integer      -> Alphabetic                        = No   NI2 keeps ZZZZZ
      *>   Alphabetic           -> Numeric                           = No   AL2 keeps 77777
      *>   Numeric/Noninteger   -> Alphanumeric                      = No   NN2 keeps PPPPP
      *>   Alphanumeric-edited  -> Numeric                           = No   AE2 keeps 88888
      *>   Alphanumeric         -> Alphanumeric-edited, Alphanumeric = Yes  OK2 becomes MOVE
      *>   Numeric/Integer      -> Numeric, Numeric-edited           = Yes  NU2 becomes 00042
      *> Rule 2 and the whole Format-2 surface are COBOL-85, and every category here is COBOL-85, so this is
      *> the rule at its introducing edition. The two Yes cells are the controls: without them a filter that
      *> refused EVERYTHING would print the same first four lines.
      *> Before PB391 the binder answered rule 2 from a SECOND, private, partial copy of table 16 instead of
      *> asking MoveTable16 - the copy had no alphabetic row or column at all - and the first four lines read
      *> NI2=[12345], AL2=[00000], NN2=[12.34], AE2=[00000].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB391CORRT16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 NI PIC 9(5) VALUE 12345.
          05 AL PIC A(5) VALUE "ABCDE".
          05 NN PIC 9(2)V99 VALUE 12.34.
          05 AE PIC XXBXX.
          05 OK PIC X(4) VALUE "MOVE".
          05 NU PIC 9(5) VALUE 42.
       01 G2.
          05 NI PIC A(5) VALUE "ZZZZZ".
          05 AL PIC 9(5) VALUE 77777.
          05 NN PIC X(5) VALUE "PPPPP".
          05 AE PIC 9(5) VALUE 88888.
          05 OK PIC X(4) VALUE "----".
          05 NU PIC 9(5) VALUE 99999.
       01  AL-E1 PIC ZZZZ9.
       01  AE-E1 PIC ZZZZ9.
       01  NU-E1 PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCD" TO AE OF G1.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "NI2=[" NI OF G2 "]".
           MOVE AL OF G2 TO AL-E1
           DISPLAY "AL2=[" AL-E1 "]".
           DISPLAY "NN2=[" NN OF G2 "]".
           MOVE AE OF G2 TO AE-E1
           DISPLAY "AE2=[" AE-E1 "]".
           DISPLAY "OK2=[" OK OF G2 "]".
           MOVE NU OF G2 TO NU-E1
           DISPLAY "NU2=[" NU-E1 "]".
           EXIT PROGRAM.
       END PROGRAM PB391CORRT16.
      *>--- test
      *> id: l1c04_corr_arith_numeric_pairs
      *> rules: [GR-14.7.6-3, 1985-GR-VI.6.4.3-2]
      *> accept: [85]
      *>---
      *> ISO §2023:14.7.6 GR3 — ADD/SUBTRACT CORRESPONDING pairs a
      *>   same-named item only when BOTH are numeric data items.
      *> cite.py --check 14.7.6 "In an ADD or SUBTRACT statement, both
      *>   of the data items are numeric data items" -> OK §2023:14.7.6 GR3
      *> Categories of the namesakes (G1 sender / G2 receiver):
      *>   A  9(3) / 9(3)            both numeric      -> pair
      *>   C  X(3) / 9(3)            sender alphanumeric
      *>   D  9(3) / ZZ9             receiver numeric-edited
      *>   E  9(3) / 9(3) BLANK WHEN ZERO  receiver numeric-edited
      *> cite.py --check 8.5.2.12 "An elementary data item described as
      *>   numeric by its PICTURE character-string and not described
      *>   with a BLANK WHEN ZERO clause" -> OK §2023:8.5.2.12 GR1
      *> cite.py --check 8.5.2.3 "An elementary data item described as
      *>   alphanumeric by its PICTURE character-string"
      *>   -> OK §2023:8.5.2.3 GR1
      *> cite.py --check 8.5.2.13 "A data item described as
      *>   numeric-edited by its PICTURE character-string"
      *>   -> OK §2023:8.5.2.13 GR1
      *> cite.py --check 8.5.2.13 "A data item described as numeric by
      *>   its PICTURE character-string and described with a BLANK WHEN
      *>   ZERO clause" -> OK §2023:8.5.2.13 GR2
      *> Start: G1 A=5 C="007" D=5 E=5; G2 A=10 C=10 D=" 10" E=10.
      *>   "ADD A= 15 C= 10 D= 10 E=010"  only A pairs: 10+5 = 15.
      *>   "SUB A= 10 C= 10 D= 10 E=010"  SUBTRACT CORRESPONDING G1
      *>                                  FROM G2: only A, 15-5 = 10.
      *> A and C of G2 are shown through A-E1 and C-E1 (PIC ZZ9); D and
      *>   E of G2 are numeric-edited and are DISPLAYed as they are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(3).
          05 C PIC X(3).
          05 D PIC 9(3).
          05 E PIC 9(3).
       01 G2.
          05 A PIC 9(3).
          05 C PIC 9(3).
          05 D PIC ZZ9.
          05 E PIC 9(3) BLANK WHEN ZERO.
       01  A-E1 PIC ZZ9.
       01  C-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO A OF G1 D OF G1 E OF G1.
           MOVE "007" TO C OF G1.
           MOVE 10 TO A OF G2 C OF G2 D OF G2 E OF G2.
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "ADD A=" A-E1 " C=" C-E1 " D=" D OF G2
                   " E=" E OF G2.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "SUB A=" A-E1 " C=" C-E1 " D=" D OF G2
                   " E=" E OF G2.
           EXIT PROGRAM.
       END PROGRAM L1C04L.
      *>--- test
      *> id: pb6721_move_corresponding_subscripted_group_interior_redefines
      *> rules: [GR-14.7.6-4, SR-14.9.25.3-13]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:14.9.25.3 SR13 names the sending and receiving
      *>   operands of MOVE CORRESPONDING; §2023:14.7.6 identifies the
      *>   corresponding items among their subordinates. The sending
      *>   group G(2) is subscripted and holds an interior REDEFINES
      *>   class (B REDEFINES A); the pairs A1, A2 and C lie in or beside
      *>   that class, and B1 has no namesake in the receiver.
      *> Start: G(1) = "AB34YY", G(2) = "XY12ZZ".
      *> MOVE CORRESPONDING G(2) TO H gives A1 "XY", A2 "12", C "ZZ";
      *>   the same statement from the unsubscripted record S, whose
      *>   interior A/B class is the same, gives "PQ", "56", "WW".
      *> Each leg fails if a pair is not moved, or if it is read from the
      *>   wrong occurrence (G(1) would give "AB 34 YY").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6721CORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G OCCURS 2.
             10 A.
                15 A1 PIC X(2).
                15 A2 PIC X(2).
             10 B REDEFINES A.
                15 B1 PIC X(4).
             10 C PIC X(2).
       01 S.
          05 A.
             10 A1 PIC X(2).
             10 A2 PIC X(2).
          05 B REDEFINES A.
             10 B1 PIC X(4).
          05 C PIC X(2).
       01 H.
          05 A.
             10 A1 PIC X(2).
             10 A2 PIC X(2).
          05 C PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB34YY" TO G(1).
           MOVE "XY12ZZ" TO G(2).
           MOVE CORRESPONDING G(2) TO H.
           DISPLAY A1 OF H " " A2 OF H " " C OF H.
           MOVE "PQ56WW" TO S.
           MOVE CORRESPONDING S TO H.
           DISPLAY A1 OF H " " A2 OF H " " C OF H.
           EXIT PROGRAM.
       END PROGRAM PB6721CORR.
      *>--- test
      *> id: l1c04_corr_occurs_redefines_subordinate
      *> rules: [GR-14.7.6-5, GR-14.9.2.4-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.7.6 GR5 — no pair under an OCCURS or REDEFINES
      *>   group that is subordinate to D1 or D2 (either side).
      *> cite.py --check 14.7.6 "Neither data item is subordinate to a
      *>   group item that is subordinate to D1 or D2 when the group
      *>   item contains an OCCURS or REDEFINES clause"
      *>   -> OK §2023:14.7.6 GR5
      *> Every namesake below is numeric (rule 3 holds) and has the
      *> same qualifiers up to D1/D2 (rule 1 holds), so only rule 5
      *> decides:
      *>   K        directly in both            -> pair (control)
      *>   OG.O1    G1's OG has OCCURS 2        -> excluded
      *>   RR.R2    G1's RR has REDEFINES       -> excluded
      *>   PG.P1    plain group on both sides   -> pair (control)
      *>   SG.S1    G2's SG has REDEFINES (the D2 side)  -> excluded
      *> Rule 5 names groups SUBORDINATE to D1/D2, so D1 itself having
      *> REDEFINES (G3R REDEFINES G3) does not exclude its K.
      *> Start: every G1 item 1 (R1/R2 overlay: both 1); every G2
      *> item 10; K OF G3R = 1.
      *>   "K= 11 P1= 11"   ADD CORRESPONDING G1 TO G2 pairs K and P1.
      *>   "O1= 10 R2= 10 S1= 10"  the three rule-5 exclusions
      *>                           stay 10.
      *>   "K= 12"          ADD CORRESPONDING G3R TO G2: K pairs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 K PIC 9(3).
          05 OG OCCURS 2.
             10 O1 PIC 9(3).
          05 RG.
             10 R1 PIC 9(3).
          05 RR REDEFINES RG.
             10 R2 PIC 9(3).
          05 PG.
             10 P1 PIC 9(3).
          05 SG.
             10 S1 PIC 9(3).
       01 G2.
          05 K PIC 9(3).
          05 OG.
             10 O1 PIC 9(3).
          05 RR.
             10 R2 PIC 9(3).
          05 PG.
             10 P1 PIC 9(3).
          05 SX PIC X(3).
          05 SG REDEFINES SX.
             10 S1 PIC 9(3).
       01 G3 PIC X(3).
       01 G3R REDEFINES G3.
          05 K PIC 9(3).
       01  K-E1 PIC ZZ9.
       01  P1-E1 PIC ZZ9.
       01  O1-E1 PIC ZZ9.
       01  R2-E1 PIC ZZ9.
       01  S1-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO K OF G1 O1 OF G1 (1) O1 OF G1 (2) R1 OF G1
                     P1 OF G1 S1 OF G1.
           MOVE 10 TO K OF G2 O1 OF G2 R2 OF G2 P1 OF G2 S1 OF G2.
           MOVE 1 TO K OF G3R.
           ADD CORRESPONDING G1 TO G2.
           MOVE K OF G2 TO K-E1
           MOVE P1 OF G2 TO P1-E1
           DISPLAY "K=" K-E1 " P1=" P1-E1.
           MOVE O1 OF G2 TO O1-E1
           MOVE R2 OF G2 TO R2-E1
           MOVE S1 OF G2 TO S1-E1
           DISPLAY "O1=" O1-E1 " R2=" R2-E1 " S1=" S1-E1.
           ADD CORRESPONDING G3R TO G2.
           MOVE K OF G2 TO K-E1
           DISPLAY "K=" K-E1.
           EXIT PROGRAM.
       END PROGRAM L1C04M.
      *>--- test
      *> id: pb5185_add_corresponding_subscript_frozen
      *> rules: [GR-14.7.6-6]
      *> accept: [2002, 2014, 2023]
      *>---
      *> §2023:14.7.6 GR6 identifies the implied statements' operands once, at the
      *> start of the statement, for ADD and SUBTRACT CORRESPONDING.
      *> TBL holds R(1) = I 1, J 5 and R(2) = I 0, J 7; I OF B starts at 1.
      *> The pair I result stores into I OF B, the subscript of the group
      *> operand R (I OF B).
      *> Pair J reads R(1), J 5, so B is "25".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5185D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  R OCCURS 2 TIMES.
               10  I  PIC 9.
               10  J  PIC 9.
       01  B.
           05  I  PIC 9.
           05  J  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "1507" TO TBL.
           MOVE 1 TO I OF B.
           MOVE 0 TO J OF B.
           ADD CORRESPONDING R (I OF B) TO B.
           DISPLAY B.
           GOBACK.
       END PROGRAM PB5185D.
