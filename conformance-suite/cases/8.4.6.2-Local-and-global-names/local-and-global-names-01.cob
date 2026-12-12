      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5786_own_data_item_beside_container_global_file_record
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5786 review R1-1, the legal reverse side of pb5786_own_data_item_hides_container_global_file_name - ISO
      *> 8.4.6.2.1 3) a) hides the WORD GX in PB5786H (its own data item is what GX names there), not the container's other global
      *> names: the record GXR of the GLOBAL file GX is still a global name, so PB5786H WRITEs it (the record identifies the
      *> container's file) and PB5786G, which owns the file, reads it back.
      *> EXPECTED OUTPUT, DERIVED: PB5786H moves its own GX (DATA) to GXR and writes it; PB5786G displays A GXR=DATA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GX ASSIGN TO "PB5786G.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD GX IS GLOBAL.
       01 GXR PIC X(4).
       PROCEDURE DIVISION.
       PA.
           OPEN OUTPUT GX.
           CALL "PB5786H".
           CLOSE GX.
           OPEN INPUT GX.
           READ GX AT END DISPLAY "EOF".
           CLOSE GX.
           DISPLAY "A GXR=" GXR.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GX PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       PB.
           MOVE GX TO GXR.
           WRITE GXR.
           EXIT PROGRAM.
       END PROGRAM PB5786H.
       END PROGRAM PB5786G.
      *>--- test
      *> id: pb5786_own_file_name_beside_container_global_data_item
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5786, the legal side of the refusals beside it - ISO 8.4.6.2.1 3) a): PB5786E declares the data item FX IS
      *> GLOBAL; PB5786F, contained in it, declares its own file FX and uses it as a file-name only (OPEN, CLOSE: a file-name is
      *> what FX names there). The container's item is untouched.
      *> EXPECTED OUTPUT, DERIVED: PB5786F displays OPENED; PB5786E then displays its own FX, still GLOB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FX GLOBAL PIC X(4) VALUE "GLOB".
       PROCEDURE DIVISION.
       PA.
           CALL "PB5786F".
           DISPLAY "A FX=" FX.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5786F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB5786F.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FXR PIC X(4).
       PROCEDURE DIVISION.
       PB.
           OPEN OUTPUT FX.
           CLOSE FX.
           DISPLAY "OPENED".
           EXIT PROGRAM.
       END PROGRAM PB5786F.
       END PROGRAM PB5786E.
      *>--- test
      *> id: pb6277-own-report-name-beside-container-global-report-sum-counter
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB6277. The container P77O declares the GLOBAL report
      *> R1 (its FD names R1) with the sum counter TOT under CFG. The
      *> contained P77I declares its OWN report R1 (an RD of the same
      *> spelling, with no entry named TOT). 8.4.6.2.1 GR1 (cite.py:
      *> OK): the set of names for a reference in P77I consists of "all
      *> names that are defined in source element B and all global names
      *> that are defined in source element A", and the normal rules for
      *> qualification and any other rules for uniqueness of reference
      *> are applied until one or more items is identified. 13.18.27.4
      *> GR1 (cite.py: OK): "All data-names subordinate to a global name
      *> are global names", so the container's TOT is in the set though
      *> P77I's own R1 hides the container's report-NAME. TOT, and TOT
      *> OF CFG, identify exactly one item, the container's counter
      *> (GR2): it has summed the one DETAIL with WS-N 4, so P77I
      *> displays " 4" for both. The container then reads its counter: " 4".
      *> A compiler that drops the container report from P77I's names
      *> because the spelling R1 is P77I's own refuses TOT at
      *> translation. 1985:X.1.3.8.2 (GR1, GR2, GR3a) is the same rule
      *> at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p77o.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       01 WS-T PIC 99 VALUE 0 GLOBAL.
       01  WS-T-E PIC Z9.
       REPORT SECTION.
       RD R1 GLOBAL CONTROL FINAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       01 CFG TYPE CF FINAL LINE PLUS 1.
          02 TOT COLUMN 1 PIC 99 SUM WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           INITIATE R1
           MOVE 4 TO WS-N
           GENERATE DET
           CALL "P77I"
           MOVE TOT TO WS-T
           MOVE WS-T TO WS-T-E
           DISPLAY "O TOT=" WS-T-E
           TERMINATE R1
           CLOSE RPF
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P77I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPG ASSIGN TO "p77i.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPG REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-T-E PIC Z9.
       REPORT SECTION.
       RD R1.
       01 DETI TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       I-1.
           MOVE TOT TO WS-T
           MOVE WS-T TO WS-T-E
           DISPLAY "I TOT=" WS-T-E
           MOVE TOT OF CFG TO WS-T
           MOVE WS-T TO WS-T-E
           DISPLAY "I TOTCFG=" WS-T-E
           EXIT PROGRAM.
       END PROGRAM P77I.
       END PROGRAM P77O.
      *>--- test
      *> id: pb1047_nearest_declaring_element
      *> rules: [GR-8.4.6.2.1-1, GR-8.4.6.2.1-3, GR-13.18.27.4-2]
      *> accept: [85]
      *>---
      *> ISO §2023:8.4.6.2.1 - a name duplicated across nested programs
      *> names the item of the NEAREST source element that declares
      *> it, after qualification (kb/Work PB1047 / PB1243)
      *> RULE §2023:8.4.6.2.1 GR1: "The set of names to be used for
      *>   determination of a referenced item consists of all names
      *>   that are defined in source element B and all global names
      *>   that are defined in source element A and in any source
      *>   elements that directly or indirectly contain source element
      *>   A. Using this set of names, the normal rules for
      *>   qualification ... are applied until one or more items is
      *>   identified."
      *> RULE §2023:8.4.6.2.1 GR3a: "If the name is declared in source
      *>   element B, the item in source element B is the referenced
      *>   item."  cite.py --check 8.4.6.2.1 "If the name is declared in
      *>   source element B, the item in source element B is the
      *>   referenced item" -> OK §2023:8.4.6.2.1 GR3a
      *> RULE §2023:8.4.6.2.1 GR3b 1.: "The item in source element A if the
      *>   name is declared in source element A."  cite.py --check
      *>   8.4.6.2.1 "The item in source element A if the name is
      *>   declared in source element A" -> OK §2023:8.4.6.2.1 GR3b 1.
      *> RULE §2023:8.4.6.2.2: "All data-names and screen-names subordinate
      *>   to a global name are global names ... All condition-names
      *>   associated with a global name are global names."
      *>   cite.py --check 8.4.6.2.2 "All data-names and screen-names
      *>   subordinate to a global name are global names" -> OK
      *> RULE §2023:8.4.6.2.3: "the scope of an index-name is identical to
      *>   that of the data-name that names the table" (cite.py --check
      *>   8.4.6.2.3 -> OK).
      *> RULE §2023:13.18.27.4 GR2: "A statement in a program contained
      *>   directly or indirectly within a program that describes a
      *>   global name may reference that name without describing it
      *>   again."  cite.py --check 13.18.27.4 "A statement in a program
      *>   contained directly or indirectly within a program that
      *>   describes" -> OK §2023:13.18.27.4 GR2
      *> NESTING: PB1047O (outer) contains PB1047M (middle), which
      *>   contains PB1047I and PB1047J. Outer and middle BOTH declare
      *>   a GLOBAL group G; the outer G alone holds Y and Z, the middle
      *>   G alone holds W. Condition-name C: outer's is FALSE, middle's
      *>   is TRUE, PB1047I's own is FALSE.
      *> EXPECTED OUTPUT, DERIVED:
      *>   I X=LOC       3) a): PB1047I declares X (in L).
      *>   I C=FALSE     3) a): PB1047I's own 88 C (false); the middle's
      *>                 C is true, so a wrong pick prints TRUE.
      *>   I IX=7        3) a) across name classes: PB1047I's data-name
      *>                 IX hides the outer table's global index-name.
      *>   I Y=OUY       2): Y is declared only under the OUTER G - a
      *>                 global name although that G's spelling is
      *>                 hidden by the middle's G (§2023:8.4.6.2.2).
      *>   I Z=OUZ W=MDW 2): one item each, from the two G groups.
      *>   I XG=MID      1) qualification first: X OF G excludes the
      *>                 local L's X; of the outer's and the middle's,
      *>                 3) b) 1. picks the middle's.
      *>   J X=MID       3) b) 1.: PB1047J declares none; the middle
      *>                 (source element A) does.
      *>   J C=TRUE      3) b) 1.: the middle's condition-name.
      *>   O Y=NEW       GR2: PB1047I's MOVE to Y wrote the OUTER item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 X PIC X(3) VALUE "OUT".
          05 Y PIC X(3) VALUE "OUY".
          05 Z PIC X(3) VALUE "OUZ".
          05 CV PIC X VALUE "O".
             88 C VALUE "P".
       01 T GLOBAL.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB1047M"
           DISPLAY "O Y=" Y
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 X PIC X(3) VALUE "MID".
          05 W PIC X(3) VALUE "MDW".
          05 CM PIC X VALUE "M".
             88 C VALUE "M".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB1047I"
           CALL "PB1047J"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L.
          05 X PIC X(3) VALUE "LOC".
          05 LC PIC X VALUE "L".
             88 C VALUE "Q".
       01 IX PIC 9 VALUE 7.
       01  IX-E PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "I X=" X
           IF C
               DISPLAY "I C=TRUE"
           ELSE
               DISPLAY "I C=FALSE"
           END-IF
           MOVE IX TO IX-E
           DISPLAY "I IX=" IX-E
           DISPLAY "I Y=" Y
           DISPLAY "I Z=" Z " W=" W
           DISPLAY "I XG=" X OF G
           MOVE "NEW" TO Y
           EXIT PROGRAM.
       END PROGRAM PB1047I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047J.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "J X=" X
           IF C
               DISPLAY "J C=TRUE"
           ELSE
               DISPLAY "J C=FALSE"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB1047J.
       END PROGRAM PB1047M.
       END PROGRAM PB1047O.
      *>--- test
      *> id: pb4432_qualified_condition_name_beside_own_index_name
      *> rules: [GR-8.4.6.2.1-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4432 review R2-1 - ISO 8.4.6.2.1 2): "If only one item is identified, it is the referenced item." Rule 1
      *> applies qualification over the whole set before rule 3 ranks it by source element. PB4432AG declares the GLOBAL
      *> item X with the condition-name RELF; PB4432AH, contained in it, declares a table INDEXED BY RELF. The written
      *> qualifier OF X reaches only the condition-name, so RELF OF X identifies one item - the container's level-88 -
      *> although PB4432AH's own index-name RELF is declared nearer: the own index-name is no candidate the qualifier reaches.
      *> EXPECTED OUTPUT, DERIVED: X holds 0, so IF RELF OF X is false: NOT; SET RELF OF X TO TRUE makes X equal the VALUE
      *> of RELF, 1, so IF RELF OF X is then true: COND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 0.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           CALL "PB4432AH".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E PIC X OCCURS 3 INDEXED BY RELF.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           IF RELF OF X DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           SET RELF OF X TO TRUE.
           IF RELF OF X DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432AH.
       END PROGRAM PB4432AG.
      *>--- test
      *> id: pb1047-two-globals-one-element-ambiguous
      *> rules: [GR-8.4.6.2.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1047 / PB5629: two global X items in ONE source element, each the subordinate of its own GLOBAL record.
      *> §2023:8.4.6.2.1 GR3b.1 narrows a name duplicated ACROSS nested source elements to the nearest element that declares
      *> it (positive twin: 85/pb1047_nearest_declaring_element); inside ONE element, qualification alone tells the two apart
      *> (§2023:8.4.2.2.1), and the unqualified `X` of PB1047B names neither uniquely (§2023:8.4.2.2.3 SR1: "uniqueness shall be
      *> established through a sequence of qualifiers that precludes any ambiguity of reference", cite.py: OK): the
      *> reference-time COBOL1639. The declarations themselves are legal (kb/Work PB5629: the subordinates are global names, and only a GLOBAL
      *> record possesses the global attribute, §2023:13.18.27.4 GR1 and GR3; positive twin:
      *> pb5629_global_subordinate_names_told_apart_by_qualification).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 GLOBAL.
          05 X PIC X(3) VALUE "G1X".
       01 G2 GLOBAL.
          05 X PIC X(3) VALUE "G2X".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB1047B"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047B.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "X=" X
           EXIT PROGRAM.
       END PROGRAM PB1047B.
       END PROGRAM PB1047A.
      *>--- test
      *> id: pb1047_global_constant_nearer_data_name
      *> rules: [GR-8.4.6.2.1-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.6.2.1 GR3b.1 across name classes - a containing
      *> program's GLOBAL data-name hides a FARTHER container's GLOBAL
      *> constant-name of the same spelling (kb/Work PB1047)
      *> RULE §2023:8.4.6.2.1 GR3b 1.: "The item in source element A if the
      *>   name is declared in source element A."  cite.py --check
      *>   8.4.6.2.1 "The item in source element A if the name is
      *>   declared in source element A" -> OK §2023:8.4.6.2.1 GR3b 1.
      *> RULE §2023:8.4.6.2.2: "A constant-name, file-name, record-name,
      *>   report-name, screen-name, or type-name described with a
      *>   GLOBAL clause is a global name. All data-names and
      *>   screen-names subordinate to a global name are global names."
      *>   cite.py --check 8.4.6.2.2 "All data-names and screen-names
      *>   subordinate to a global name are global names" -> OK
      *> (The constant entry is COBOL-2002, §2023:13.10; hence this edition.)
      *> NESTING: PB1047K (outer) declares CONSTANT K GLOBAL "OUK" and
      *>   contains PB1047N (middle, a GLOBAL group H holding K "MDK")
      *>   and PB1047S (declares no K). PB1047N contains PB1047T.
      *> EXPECTED OUTPUT, DERIVED:
      *>   T K=MDK  PB1047T declares no K; its container PB1047N does
      *>            (a global data-name) - 3) b) 1. - so the outer
      *>            constant, one element farther, is not referenced.
      *>   S K=OUK  control: PB1047S's only K is the outer constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT GLOBAL AS "OUK".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB1047N"
           CALL "PB1047S"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H GLOBAL.
          05 K PIC X(3) VALUE "MDK".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB1047T"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047T.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "T K=" K
           EXIT PROGRAM.
       END PROGRAM PB1047T.
       END PROGRAM PB1047N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1047S.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "S K=" K
           EXIT PROGRAM.
       END PROGRAM PB1047S.
       END PROGRAM PB1047K.
      *>--- test
      *> id: pb4432_container_global_condition_name_beside_other_index_name
      *> rules: [GR-8.4.6.2.1-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4432 review R1-1, the legal side of the refusals beside it - ISO 8.4.6.2.1 3) b) 2.: "The item in the
      *> containing source element if the name is not declared in source element A and is declared in the source element
      *> containing source element A." PB4432AC declares the GLOBAL item X with the condition-name RELF; PB4432AD, contained
      *> in it, declares a table T1 INDEXED BY SPARE-IX, a different spelling, so RELF is declared in PB4432AD's container
      *> only and names the container's condition-name.
      *> EXPECTED OUTPUT, DERIVED: X holds 1, the VALUE of RELF, so IF RELF is true in PB4432AD: COND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X IS GLOBAL PIC 9 VALUE 1.
          88 RELF VALUE 1.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           CALL "PB4432AD".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432AD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E PIC X OCCURS 3 INDEXED BY SPARE-IX.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           IF RELF DISPLAY "COND" ELSE DISPLAY "NOT" END-IF.
           EXIT PROGRAM.
       END PROGRAM PB4432AD.
       END PROGRAM PB4432AC.
      *>--- test
      *> id: pb4432_own_condition_name_beside_container_global_index_name
      *> rules: [GR-8.4.6.2.1-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4432, the legal side of the refusals beside it - ISO 8.4.6.2.1 3) a): "If the name is declared in source
      *> element B, the item in source element B is the referenced item." PB4432P declares the GLOBAL table T1 INDEXED BY
      *> RELF and uses its index; PB4432Q, contained in it, declares its own condition-name RELF. In PB4432Q, RELF is the
      *> condition-name (SET RELF TO TRUE makes X equal its VALUE, 1, and IF RELF is then true); PB4432P's index is the
      *> same one before and after the call.
      *> EXPECTED OUTPUT, DERIVED: PB4432P sets its index to 2 and stores 7 in E (2); PB4432Q displays COND (its
      *> condition-name is true after SET ... TO TRUE) and 1 (X); PB4432P then displays E (RELF), which still names
      *> element 2: 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS GLOBAL.
          05 E PIC 9 OCCURS 3 INDEXED BY RELF.
       01  E-E1 PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           SET RELF TO 2.
           MOVE 7 TO E (RELF).
           CALL "PB4432Q".
           MOVE E (RELF) TO E-E1
           DISPLAY E-E1.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4432Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
          88 RELF VALUE 1.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           SET RELF TO TRUE.
           IF RELF DISPLAY "COND" END-IF.
           MOVE X TO X-E
           DISPLAY X-E.
           EXIT PROGRAM.
       END PROGRAM PB4432Q.
       END PROGRAM PB4432P.
      *>--- test
      *> id: pb4196-contained-qualified-reference-reaches-global-data-item-beside-report-entry
      *> rules: [GR-8.4.6.2.1-3, SR-8.4.2.2.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4196, the limit of its rule. OUTERP declares ONE data item PV, under the GLOBAL record G1 (value 5); the
      *> contained INNER declares a report entry PV in its REPORT SECTION. 8.4.6.2.1 rule 1 applies "the normal rules for
      *> qualification" to the set of names first, and the reference PV OF G1 reaches G1's PV only: the report entry PV
      *> is subordinate to DET-1, not to G1 (8.4.2.2.3 SR4: "Each data-name-2 shall be the name associated with a
      *> level number to which the item being qualified is subordinate"). Rule 3a ranks only what the qualifiers reach, so the nearer
      *> report entry hides nothing here, and MOVE PV OF G1 TO W moves 5: DISPLAY of W shows " 5". This test can fail in one
      *> way: the report entry hides the container's PV whatever the qualifiers say, and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196f.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       01  W-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           MOVE PV OF G1 TO W.
           MOVE W TO W-E
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196F.
