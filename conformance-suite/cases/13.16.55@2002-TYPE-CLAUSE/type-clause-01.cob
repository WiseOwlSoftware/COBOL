      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-type-excluded-clauses
      *> rules: [2002-GR-13.16.55.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR1 - "The effect of the TYPE clause is as
      *> though the data description identified by type-name-1 had been
      *> coded in place of the TYPE clause, excluding the level-number,
      *> name, alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF
      *> clauses specified for type-name-1".
      *> T is a level-1 type declaration carrying GLOBAL and SELECT WHEN
      *> IS-A, with VALUEs on its subordinates. R-SUB is a level-05 item
      *> of TYPE T and V a level-01 item of TYPE T:
      *>  - level-number and name excluded: R-SUB keeps level 05 and its
      *>    own name, and T's subordinates are reached as OF R-SUB / OF V;
      *>  - GLOBAL and SELECT WHEN excluded: both are permitted only at
      *>    level 1 (§2002:13.16.25.2 SR1 b, "A data description entry
      *>    whose level-number is 1"; §2002:13.16.49.2 SR1, "may be
      *>    specified only at the 01 level of a record description
      *>    entry"), so the level-05 R-SUB is valid only because neither
      *>    is copied; a SELECT WHEN in working-storage has no effect
      *>    (§2002:13.16.49.3 GR2), so V is plain data;
      *>  - TYPEDEF excluded: R-SUB, R-E and V have storage and VALUEs
      *>    ("A type declaration has no storage associated with it",
      *>    §2002:13.16.56.3 GR2, would otherwise apply to them);
      *>  - the rest is copied: PICTUREs, VALUEs and the 88 IS-A.
      *> The non-carriage of GLOBAL to V is also shown by the refusal
      *> g2-type-global-not-carried beside this case. Alignment is not
      *> observable: WiseOwl COBOL treats every byte as a natural
      *> boundary (docs/conformance DOC-A.1-197).
      *> DERIVATION
      *>  REC = R-X "R" + R-SUB (T-TAG "A", T-VAL "TTT") + R-E (PIC 9(3)
      *>  VALUE 42 -> "042")                 -> "REC=RATTT042"
      *>                                     -> "TAG=A VAL=TTT E=042"
      *>  1 + 1 + 3 + 3 = 8 positions, MOVEd to PIC 99 -> "LEN=08"
      *>  MOVE "BXYZ" TO V (group move)      -> "V=BXYZ"
      *>  T-TAG OF V is "B", IS-A is VALUE "A" -> "V NOT IS-A"
      *>  MOVE "QBCDE007" TO REC: R-X=Q T-TAG=B T-VAL=CDE R-E=007
      *>                                     -> "TAG=B VAL=CDE E=007"
      *>  the nested G2TYX01I sees the type-name T, because "The GLOBAL
      *>  clause applies to the scope of the type-name" (§2002:13.16.56.3
      *>  GR3), and W TYPE T takes T's VALUEs    -> "W=ATTT"
      *> A leg fails if a clause excluded by GR1 is copied (the level-05
      *> entry would be refused, or R-SUB would have no storage), or if
      *> a clause GR1 copies (PICTURE, VALUE, the 88) is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF GLOBAL SELECT WHEN IS-A.
           05  T-TAG PIC X VALUE "A".
               88  IS-A VALUE "A".
           05  T-VAL PIC X(3) VALUE "TTT".
       01  E TYPEDEF PIC 9(3) VALUE 42.
       01  REC.
           05  R-X PIC X VALUE "R".
           05  R-SUB TYPE T.
           05  R-E TYPE E.
       01  V TYPE T.
       01  WS-LEN PIC 99.
       PROCEDURE DIVISION.
           DISPLAY "REC=" REC.
           DISPLAY "TAG=" T-TAG OF R-SUB " VAL=" T-VAL OF R-SUB
                   " E=" R-E.
           MOVE FUNCTION LENGTH(REC) TO WS-LEN.
           DISPLAY "LEN=" WS-LEN.
           MOVE "BXYZ" TO V.
           DISPLAY "V=" V.
           IF IS-A OF V DISPLAY "V IS-A" ELSE DISPLAY "V NOT IS-A".
           MOVE "QBCDE007" TO REC.
           DISPLAY "TAG=" T-TAG OF R-SUB " VAL=" T-VAL OF R-SUB
                   " E=" R-E.
           CALL "G2TYX01I".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX01I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "W=" W.
           GOBACK.
       END PROGRAM G2TYX01I.
       END PROGRAM G2TYX01.
      *>--- test
      *> id: g2-type-global-not-carried
      *> rules: [2002-GR-13.16.55.3-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR1 - the GLOBAL clause "specified for
      *> type-name-1" is excluded from the subject of a TYPE entry. T is
      *> GLOBAL, so the contained program may use the type-name (W TYPE
      *> T: "The GLOBAL clause applies to the scope of the type-name",
      *> §2002:13.16.56.3 GR3), but V TYPE T is not a global name, so
      *> DISPLAY V in the contained program references a name no entry
      *> of that program declares or makes available (§2002:13.16.25 "A
      *> global name is available to every program contained within the
      *> program that declares it"; V is not one). Refused at DISPLAY V.
      *> This refusal sits beside the accepted g2-type-excluded-clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF GLOBAL PIC X(4) VALUE "TTTT".
       01  V TYPE T.
       PROCEDURE DIVISION.
           CALL "G2TYX02I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYX02I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W TYPE T.
       PROCEDURE DIVISION.
           DISPLAY W.
           DISPLAY V.
           GOBACK.
       END PROGRAM G2TYX02I.
       END PROGRAM G2TYX02.
      *>--- test
      *> id: g2-type-cd-group-hierarchy
      *> rules: [2002-GR-13.16.55.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR2 - "If type-name-1 describes a group item:
      *> a) the subject of the entry is a group whose subordinate
      *> elements have the same names, descriptions, and hierarchy as the
      *> subordinate elements of type-name-1, b) the level-numbers of
      *> items subordinate to that group are adjusted, if necessary, to
      *> preserve the hierarchy of type-name-1". In 2002 the subject may
      *> be a record under a CD (§2002:A.1.1 "The communication
      *> description entry is followed by none, one, or more record
      *> description entries"), a reach no 2023 case shows. CREC is a
      *> level-1 CD record of TYPE T; CR-SUB, at level 05 of the CD
      *> record CREC2, is of TYPE T too, so T's 05/10 hierarchy is
      *> re-levelled under it (GR2 b). An output CD has no fixed record
      *> length, and both records implicitly redefine its area
      *> (§2002:A.1.2.2 SR9); each is displayed right after its MOVE.
      *> DERIVATION (T = T-A X(2), T-B group of T-B1 X(3), T-B2 9(2)):
      *>  MOVE "ABCDE12" TO CREC (group move, left to right)
      *>    T-A=AB  T-B1=CDE  T-B2=12  T-B=CDE12
      *>    -> "A=AB B1=CDE B2=12 B=CDE12"
      *>  MOVE "XYZPQR34" TO CREC2: CR-X=X, CR-SUB = "YZPQR34"
      *>    -> "SUB-A=YZ SUB-B1=PQR SUB-B2=34"
      *>  each subject holds the 2+3+2 = 7 alphanumeric positions of
      *>  T (§2002:15.39.3 RV3); the integer 7 is MOVEd to unsigned
      *>  PIC 99 items (§2002:14.8.24.3 GR4b: decimal-point alignment,
      *>  zero fill; GR4b 2.: no sign), so each holds 07, and a DISPLAY
      *>  item is transferred as it is (§2002:14.8.10.3 GR4)
      *>    -> "LEN=07 LEN2=07"
      *> A leg fails if the CD record's TYPE is not expanded (the names
      *> would not resolve), if the subordinate subject loses the T-B
      *> hierarchy (T-B would not hold CDE12) or if the lengths differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  T-A PIC X(2).
           05  T-B.
               10  T-B1 PIC X(3).
               10  T-B2 PIC 9(2).
       01  WS-LEN PIC 99.
       01  WS-LEN2 PIC 99.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CREC TYPE T.
       01  CREC2.
           05  CR-X PIC X.
           05  CR-SUB TYPE T.
       PROCEDURE DIVISION.
           MOVE "ABCDE12" TO CREC.
           DISPLAY "A=" T-A OF CREC " B1=" T-B1 OF CREC
                   " B2=" T-B2 OF CREC " B=" T-B OF CREC.
           MOVE "XYZPQR34" TO CREC2.
           DISPLAY "SUB-A=" T-A OF CR-SUB OF CREC2
                   " SUB-B1=" T-B1 OF CR-SUB
                   " SUB-B2=" T-B2 OF CR-SUB.
           MOVE FUNCTION LENGTH(CREC) TO WS-LEN.
           MOVE FUNCTION LENGTH(CR-SUB) TO WS-LEN2.
           DISPLAY "LEN=" WS-LEN " LEN2=" WS-LEN2.
           GOBACK.
       END PROGRAM G2TYP02.
      *>--- test
      *> id: g2-type-subject-value-overrides
      *> rules: [2002-GR-13.16.55.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR3 - "If a VALUE clause is specified in the
      *> data description of the subject of the entry, that VALUE clause
      *> applies and any VALUE clause specified in the description of
      *> type-name-1 is ignored for this entry."
      *> Every leg pairs a subject that writes its own VALUE with a twin
      *> that does not, so the twin shows type-name-1's VALUE is copied
      *> (§2002:13.16.55.3 GR1) and the subject shows it is ignored:
      *>  - working-storage, elementary (X / Y of TYPE T VALUE "AAA") and
      *>    group (Z / W of TYPE GV VALUE "QQ12"), at initial state
      *>    (§2002:13.16.61.3 GR4c);
      *>  - a record under an output CD (CR), at initial state; CR is the
      *>    CD's only record, so it may carry a VALUE (§2002:A.1.2.2 SR9,
      *>    "only the first redefinition may contain VALUE clauses");
      *>  - INITIALIZE ... ALL TO VALUE, whose receiving items are those
      *>    whose entry has a VALUE clause (§2002:14.8.19.3 GR5c), in
      *>    working-storage, the CD record, and the linkage section,
      *>    where VALUE takes effect only by INITIALIZE (§2002:13.16.61.3
      *>    GR3).
      *> DERIVATION
      *>  initial: X=BBB (own) Y=AAA (type) Z=RR34 (own) W=QQ12 (type)
      *>  CR=CCC (own)        -> "X=BBB Y=AAA Z=RR34 W=QQ12 CR=CCC"
      *>  MOVE "ZZZ" then INITIALIZE X Y CR ALL TO VALUE
      *>                      -> "X=BBB Y=AAA CR=CCC"
      *>  the contained G2TYV01L INITIALIZEs its linkage items L1 (own
      *>  VALUE "LLL") and L2 (type VALUE) over the caller's "ZZZ"
      *>                      -> "L1=LLL L2=AAA"
      *> A leg fails if the subject takes the type's VALUE (X, Z, CR or
      *> L1 would show AAA/QQ12) or if the type's VALUE is dropped for
      *> the twins (Y, W, L2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYV01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF GLOBAL PIC X(3) VALUE "AAA".
       01  GV TYPEDEF VALUE "QQ12".
           05  H1 PIC X(2).
           05  H2 PIC 9(2).
       01  X TYPE T VALUE "BBB".
       01  Y TYPE T.
       01  Z TYPE GV VALUE "RR34".
       01  W TYPE GV.
       01  ARG1 PIC X(3) VALUE "ZZZ".
       01  ARG2 PIC X(3) VALUE "ZZZ".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR TYPE T VALUE "CCC".
       PROCEDURE DIVISION.
           DISPLAY "X=" X " Y=" Y " Z=" Z " W=" W " CR=" CR.
           MOVE "ZZZ" TO X Y CR.
           INITIALIZE X Y CR ALL TO VALUE.
           DISPLAY "X=" X " Y=" Y " CR=" CR.
           CALL "G2TYV01L" USING ARG1 ARG2.
           DISPLAY "L1=" ARG1 " L2=" ARG2.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYV01L.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 TYPE T VALUE "LLL".
       01  L2 TYPE T.
       PROCEDURE DIVISION USING L1 L2.
           INITIALIZE L1 L2 ALL TO VALUE.
           GOBACK.
       END PROGRAM G2TYV01L.
       END PROGRAM G2TYV01.
      *>--- test
      *> id: g2-type-groups-print-in-generate-terminate
      *> rules: [2002-GR-13.16.55.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR5 - "Report groups are printed only during
      *> the execution of a GENERATE or a TERMINATE statement. Detail
      *> report groups are printed when referenced explicitly in a
      *> GENERATE statement. All other report groups are printed
      *> implicitly according the general rules that follow."
      *> Each group's USE BEFORE REPORTING declarative DISPLAYs its name
      *> ("The declarative is invoked just before the named report group
      *> is produced", §2002:14.8.45.3 GR8), and the main line DISPLAYs a
      *> marker after each statement, so the output places every
      *> printing inside the statement that caused it.
      *> DERIVATION
      *>  INITIATE R prints nothing         -> "AFTER INITIATE" first
      *>  first GENERATE DA-G: RH as the first group (§2002:13.16.55.3
      *>  GR6a), PH before the first body group (GR6b), CH FINAL at the
      *>  first GENERATE after INITIATE (GR6c 1.), then DA (GR6d)
      *>                                    -> "  RH" "  PH" "  CH" "  DA"
      *>                                    -> "AFTER GENERATE 1"
      *>  second GENERATE DA-G: FINAL never breaks, so only the detail
      *>                                    -> "  DA" "AFTER GENERATE 2"
      *>  DB-G is never named in a GENERATE, so it is never printed
      *>  (no "  DB" anywhere)
      *>  TERMINATE R: CF FINAL (GR6e 2.), PF last on the page (GR6f),
      *>  "the page footing on the last page is immediately followed by
      *>  the report footing" (GR6)         -> "  CF" "  PF" "  RF"
      *>                                    -> "AFTER TERMINATE"
      *>  R2 is INITIATEd and TERMINATEd with no GENERATE: its RH is
      *>  printed only at a first GENERATE (GR6a) and its RF only if a
      *>  GENERATE was executed since INITIATE (GR6g), so nothing
      *>                                    -> "R2 DONE" alone
      *> A leg fails if a group prints at INITIATE, outside a GENERATE or
      *> TERMINATE, or a detail prints without its own GENERATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G2TYP13.TXT".
           SELECT PRT2 ASSIGN TO "G2TYP13B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  PRT2 REPORT IS R2.
       REPORT SECTION.
       RD  R CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  RH-G TYPE REPORT HEADING LINE 1.
           03  COLUMN 1 PIC XX VALUE "RH".
       01  PH-G TYPE PAGE HEADING LINE 2.
           03  COLUMN 1 PIC XX VALUE "PH".
       01  CH-G TYPE CONTROL HEADING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CH".
       01  DA-G TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "DA".
       01  DB-G TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "DB".
       01  CF-G TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CF".
       01  PF-G TYPE PAGE FOOTING LINE 19.
           03  COLUMN 1 PIC XX VALUE "PF".
       01  RF-G TYPE REPORT FOOTING LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "RF".
       RD  R2 PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 6 FOOTING 8.
       01  RH2-G TYPE RH LINE 1.
           03  COLUMN 1 PIC XXX VALUE "RH2".
       01  DE2-G TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC XXX VALUE "DE2".
       01  RF2-G TYPE RF LINE PLUS 1.
           03  COLUMN 1 PIC XXX VALUE "RF2".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH SECTION.
           USE BEFORE REPORTING RH-G.
       U-RH-1.
           DISPLAY "  RH".
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-1.
           DISPLAY "  PH".
       U-CH SECTION.
           USE BEFORE REPORTING CH-G.
       U-CH-1.
           DISPLAY "  CH".
       U-DA SECTION.
           USE BEFORE REPORTING DA-G.
       U-DA-1.
           DISPLAY "  DA".
       U-DB SECTION.
           USE BEFORE REPORTING DB-G.
       U-DB-1.
           DISPLAY "  DB".
       U-CF SECTION.
           USE BEFORE REPORTING CF-G.
       U-CF-1.
           DISPLAY "  CF".
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-1.
           DISPLAY "  PF".
       U-RF SECTION.
           USE BEFORE REPORTING RF-G.
       U-RF-1.
           DISPLAY "  RF".
       U-RH2 SECTION.
           USE BEFORE REPORTING RH2-G.
       U-RH2-1.
           DISPLAY "  RH2".
       U-RF2 SECTION.
           USE BEFORE REPORTING RF2-G.
       U-RF2-1.
           DISPLAY "  RF2".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT PRT PRT2.
           INITIATE R.
           DISPLAY "AFTER INITIATE".
           GENERATE DA-G.
           DISPLAY "AFTER GENERATE 1".
           GENERATE DA-G.
           DISPLAY "AFTER GENERATE 2".
           TERMINATE R.
           DISPLAY "AFTER TERMINATE".
           INITIATE R2.
           TERMINATE R2.
           DISPLAY "R2 DONE".
           CLOSE PRT PRT2.
           GOBACK.
       END PROGRAM G2TYP13.
      *>--- test
      *> id: g2-type-group-lower-limits
      *> rules: [2002-GR-13.16.55.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.3 GR8 - "The lower limit is defined to be the
      *> lowermost permitted line on the page that may be occupied by the
      *> report group's last line", items a) to g). A relative body group
      *> other than the first since INITIATE is page-fit tested: "If the
      *> trial sum is less than or equal to the lower limit for the
      *> report group, the page fit is declared successful"
      *> (§2002:13.16.33.3 GR4), otherwise a page advance precedes it and
      *> "if that report group is the first body group to be printed on
      *> the current page, the line number is given by the FIRST DETAIL
      *> integer" (§2002:13.16.33.3 GR5b). Each printed report file is
      *> read back byte by byte (the implementor's line feed ends a line,
      *> form feed advances a page) and its non-blank lines DISPLAYed.
      *> R: PAGE LIMIT 14, HEADING 1, FIRST DETAIL 4, LAST CONTROL
      *> HEADING 5, LAST DETAIL 8, FOOTING 11; CONTROL CK; DE, CH and CF
      *> are LINE PLUS 1; CK changes from A to B before the sixth detail.
      *>  b) RH not on a page by itself: lower limit is the line before
      *>     PH's first line 2, i.e. line 1, and RH LINE 1 is on it;
      *>  c) PH lower limit FIRST DETAIL - 1 = 3: PH ends on line 3;
      *>  e) detail lower limit LAST DETAIL 8: D1..D4 on 5..8; D5's trial
      *>     sum 9 > 8, so D5 opens page 2 at FIRST DETAIL 4;
      *>  f) CF lower limit FOOTING 11: CF(A) trial 5 fits on page 2, and
      *>     at TERMINATE CF(B) prints on line 9 of page 3, BELOW LAST
      *>     DETAIL but within FOOTING;
      *>  d) CH lower limit LAST CONTROL HEADING 5: CH(B) trial 6 > 5, so
      *>     CH(B) opens page 3 at line 4 (while D5 at line 4 and CF(A) at
      *>     5 stayed on page 2);
      *>  g) PF lower limit is the page limit: PF's last line PZ is on 14.
      *> R2: PAGE LIMIT 6, FIRST DETAIL 3; its RH has NEXT GROUP NEXT
      *> PAGE, so it "is printed on the first page of the report as the
      *> only report group on that page" (§2002:13.16.35.3 GR3c):
      *>  a) RH on a page by itself: lower limit is the page limit 6, so
      *>     its second line RB is on line 6; DE then opens page 2 at 3.
      *> A leg fails if any group is printed below its lower limit, or a
      *> group that fits (CF(A), CF(B)) is moved to a new page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G2TYP08.TXT".
           SELECT CHK ASSIGN TO "G2TYP08.TXT".
           SELECT PRT2 ASSIGN TO "G2TYP08B.TXT".
           SELECT CHK2 ASSIGN TO "G2TYP08B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       FD  PRT2 REPORT IS R2.
       FD  CHK2.
       01  CHK2-REC PIC X.
       WORKING-STORAGE SECTION.
       01  CK      PIC X     VALUE "A".
       01  N       PIC 9     VALUE 0.
       01  K       PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS CK
           PAGE LIMIT IS 14 LINES HEADING 1 FIRST DETAIL 4
           LAST CONTROL HEADING 5 LAST DETAIL 8 FOOTING 11.
       01  RH-G TYPE RH LINE 1.
           03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH-G TYPE PH.
           03  LINE 2.
               05  COLUMN 1 PIC X(2) VALUE "PH".
           03  LINE 3.
               05  COLUMN 1 PIC X(2) VALUE "P3".
       01  CH-G TYPE CH CK LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "CH".
       01  DE-G TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
           03  COLUMN 2 PIC 9 SOURCE N.
       01  CF-G TYPE CF CK LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "CF".
       01  PF-G TYPE PF.
           03  LINE 12.
               05  COLUMN 1 PIC X(2) VALUE "PF".
           03  LINE 14.
               05  COLUMN 1 PIC X(2) VALUE "PZ".
       RD  R2 PAGE LIMIT IS 6 LINES HEADING 1 FIRST DETAIL 3.
       01  RH2-G TYPE RH NEXT GROUP NEXT PAGE.
           03  LINE 1.
               05  COLUMN 1 PIC X(2) VALUE "RA".
           03  LINE 6.
               05  COLUMN 1 PIC X(2) VALUE "RB".
       01  DE2-G TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 9
               MOVE K TO N
               IF K = 6
                   MOVE "B" TO CK
               END-IF
               GENERATE DE-G
           END-PERFORM.
           TERMINATE R.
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
           OPEN OUTPUT PRT2.
           INITIATE R2.
           GENERATE DE2-G.
           TERMINATE R2.
           CLOSE PRT2.
           DISPLAY "R2".
           MOVE "N" TO WS-EOF.
           MOVE 0 TO WS-LN WS-I.
           MOVE 1 TO WS-PG.
           OPEN INPUT CHK2.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK2-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK2.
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
                   ADD 1 TO WS-PG
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "P" WS-PG " LINE " WS-LN " [" WS-LINE(1:2) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G2TYP08.
      *>--- test
      *> id: g2-type-same-as-subject
      *> rules: [2002-SR-13.16.55.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR1 - "The description of any data item
      *> subordinate to type-name-1 shall not contain a SAME AS clause
      *> that references the subject of this entry or any group item to
      *> which this entry is subordinate." WS-REC is the subject of
      *> TYPE T, and T-B, subordinate to T, is SAME AS WS-REC.
      *> WS-REC is a level 1 group in working storage, so the SAME AS
      *> target itself is legal (§2002:13.16.47.2 SR7). The same cycle
      *> is also forbidden from the SAME AS side (§2002:13.16.47.2 SR4:
      *> WS-REC's description holds TYPE T, the record T-B is under);
      *> the two rules are mirror images and cannot be separated.
      *> Expected: refused with the SAME AS cycle diagnostic COBOL1557
      *> at line 25 (T-B). Fails if the TYPE subject is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  T-A PIC X(4).
           05  T-B SAME AS WS-REC.
       01  WS-REC TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
      *>--- test
      *> id: g2-type-page-groups-page-limit
      *> rules: [2002-SR-13.16.55.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR12 - "PAGE HEADING and PAGE FOOTING and the
      *> OR PAGE phrase are allowed only if a PAGE clause that defines
      *> the page limit is specified in the report description entry."
      *> The granted form: R has PAGE LIMIT 6, so a PH, a PF and a
      *> CH ... OR PAGE are all written, accepted and printed.
      *> Layout: HEADING 1, FIRST DETAIL 2, LAST DETAIL 4, FOOTING 5.
      *>  PH LINE 1; CH ON CTL OR PAGE LINE PLUS 1; DE LINE 3 (absolute,
      *>  at the upper limit of a detail, the line after the OR PAGE
      *>  heading, §2002:13.16.55.3 GR7); PF LINE 6 (FOOTING + 1).
      *> Each group's USE BEFORE REPORTING procedure displays its name
      *> and PAGE-COUNTER ("invoked just before the named report group
      *> is produced", §2002:14.8.45.3 GR8); LINE-COUNTER is shown after
      *> each GENERATE ("the line number within the page of the most
      *> recent line to have been printed", §2002:13.16.33.3 GR1).
      *> DERIVATION:
      *>  INITIATE: PAGE-COUNTER 1 (§2002:8.4.2.14.3 GR2).
      *>  GENERATE 1 (first body group, no page fit test): the page
      *>   heading "is printed immediately before, and on the same page
      *>   as, the chronologically first body group" (§2002:13.16.55.3
      *>   GR6 b) -> "PH 1"; CH on the first GENERATE (GR6 c 1.) ->
      *>   "CH 1"; detail -> "DE 1" at line 3 (§2002:13.16.33.3 GR5a
      *>   -> "LC 3".
      *>  GENERATE 2: the detail's USE procedure is performed "Before
      *>   any page fit processing, if the associated report group is a
      *>   body group" (§2002:14.8.45.3 GR9c -> "DE 1". Absolute first
      *>   LINE 3 is not greater than LINE-COUNTER 3, so the page fit is
      *>   declared unsuccessful (§2002:13.16.33.3 GR4b: page advance
      *>   (§2002:14.8.15.3 GR6): "If a page footing is defined it is
      *>   printed" -> "PF 1"; PAGE-COUNTER becomes 2; PH -> "PH 2";
      *>   "The OR PAGE phrase causes the associated control heading to
      *>   be printed in addition after each page advance"
      *>   (§2002:13.16.55.3 GR6c -> "CH 2"; detail at line 3 -> "LC 3".
      *>  TERMINATE: no control footing; the page footing ends the last
      *>   page (GR6 f) -> "PF 2".
      *> Fails if PH, PF or OR PAGE is refused with a page limit
      *> present, or if any of them is not printed where GR6 puts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G2TYP12.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  CTL     PIC X     VALUE "A".
       01  WS-PC   PIC 9.
       01  WS-LC   PIC 9.
       REPORT SECTION.
       RD  R CONTROL IS CTL
           PAGE LIMIT IS 6 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 4 FOOTING 5.
       01  PH-G TYPE PAGE HEADING LINE 1.
           03  COLUMN 1 PIC XX VALUE "PH".
       01  CH-G TYPE CONTROL HEADING ON CTL OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CH".
       01  DE-G TYPE DETAIL LINE 3.
           03  COLUMN 1 PIC XX VALUE "DE".
       01  PF-G TYPE PAGE FOOTING LINE 6.
           03  COLUMN 1 PIC XX VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-1.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "PH " WS-PC.
       U-CH SECTION.
           USE BEFORE REPORTING CH-G.
       U-CH-1.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "CH " WS-PC.
       U-DE SECTION.
           USE BEFORE REPORTING DE-G.
       U-DE-1.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "DE " WS-PC.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-1.
           MOVE PAGE-COUNTER TO WS-PC.
           DISPLAY "PF " WS-PC.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE-G.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LC " WS-LC.
           GENERATE DE-G.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LC " WS-LC.
           TERMINATE R.
           CLOSE PRT.
           GOBACK.
       END PROGRAM G2TYP12.
      *>--- test
      *> id: g2-type-cd-strong-renames
      *> rules: [2002-SR-13.16.55.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR3 - "If type-name-1 is described with the
      *> STRONG phrase, the subject of the entry shall not be renamed in
      *> whole or in part." The subject here is CD-REC, a record under an
      *> OUTPUT CD (a 2002-only reach, §2002:A.1.1), and the level-66
      *> CD-RN renames T-A OF CD-REC, part of it. Expected: COBOL5992 at
      *> the 66 entry (line 29). Every strongly-typed record under a CD
      *> also implicitly redefines the CD's record area (§2002:A.1.2.2
      *> SR9), so SR4 (COBOL5991) is unavoidably violated as well; the
      *> refusal pins the RENAMES diagnostic, which only an SR3 check
      *> produces. Fails if a RENAMES in a CD record is not checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  T-A PIC X(4).
           05  T-B PIC X(3).
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CD-REC TYPE T.
       66  CD-RN RENAMES T-A.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
      *>--- test
      *> id: g2-type-cd-strong-record
      *> rules: [2002-SR-13.16.55.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR4 - "If type-name-1 is described with the
      *> STRONG phrase, the subject of the entry shall not be implicitly
      *> or explicitly redefined in whole or in part." §2002:A.1.2.2 SR9:
      *> "Record description entries subordinate to an output CD entry
      *> implicitly redefine the record area established by the output
      *> CD entry." So CD-OREC, the ONLY record of the output CD and of
      *> STRONG type T, is implicitly redefined: a 2002-only reach (2023
      *> has no CD). Expected: COBOL5991 at line 27. Fails if a single
      *> record under a CD is not treated as an implicit redefinition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  T-A PIC X(4).
           05  T-B PIC X(3).
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CD-OREC TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
      *>--- test
      *> id: g2-type-cd-usage-group
      *> rules: [2002-SR-13.16.55.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR5 - "No group item to which the subject of
      *> the entry is subordinate shall contain a GROUP-USAGE, SIGN, or
      *> USAGE clause." The record after a CD is an ordinary data
      *> description entry (§2002:A.1.1), so the rule reaches it: A, a
      *> record under an output CD, carries USAGE DISPLAY and X TYPE TT
      *> is subordinate to it. Expected: COBOL1538 at line 25 (X).
      *> Fails if the CD record's entries escape the check.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TT TYPEDEF.
           05  TT1 PIC X.
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  A USAGE DISPLAY.
           05  X TYPE TT.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
      *>--- test
      *> id: g2-type-cd-strong-level
      *> rules: [2002-SR-13.16.55.2-6]
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR6 - "If type-name-1 is described with the
      *> STRONG phrase, the subject of the entry shall be specified only
      *> with level number 1 or be subordinate to a type declaration that
      *> includes the STRONG phrase." CD-S is at level 05 in CD-REC, a
      *> record under an output CD (a 2002-only reach, §2002:A.1.1), and
      *> CD-REC is no type declaration. Expected: COBOL1532 at line 28.
      *> CD-S also shares the implicitly redefined CD record area
      *> (§2002:A.1.2.2 SR9), so SR4 (COBOL5991) fires too; the refusal
      *> pins the level diagnostic only an SR6 check produces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2TYP06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  T-A PIC X(4).
           05  T-B PIC X(3).
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CD-REC.
           05  CD-S TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
