      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3347_switch_condition_name_beside_level88
      *> rules: [SR-8.4.2.2.1-1, SR-8.4.2.2.3-1, SR-8.4.2.2.3-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3347. A SPECIAL-NAMES switch condition-name (8.3.2.2.4: "identifies an on or off status defined in
      *> the SPECIAL-NAMES paragraph") and a level-88 are the SAME type of user-defined word, so one source element
      *> may declare both spellings (8.3.2.2 asks for one TYPE per word) - but the name is then not unique, and
      *> 8.4.2.2.1 requires qualification unless "1) No other name has the identical spelling". The condition-name
      *> qualifies by its conditional variable (8.4.2.2.3 SR5), so `S-ON OF V` names the level-88 and nothing else;
      *> the switch condition-name has no hierarchy and takes no qualifier. S-OFF is declared once, so the bare
      *> reference is unique and is the switch's OFF status condition. The program declares the pair legally and
      *> refers to it only where the reference identifies one resource (8.4.2.1).
      *>   cite.py --check 8.4.2.2.1 "No other name has the identical spelling." -> OK
      *>   cite.py --check 8.4.2.2.3 "The qualification of a condition-name may include the conditional variable with
      *>     which the condition-name is associated" -> OK
      *> V = 2: S-ON OF V (the level-88, VALUE 1) is false -> Q1-FALSE. SWITCH-31 is not set externally, so it is OFF
      *> (12.3.7 GR2 status; the implementor-defined default): S-OFF is true -> SW-OFF. V = 1: S-ON IN V -> Q2-TRUE.
      *> A leg fails if the bare declaration pair draws a diagnostic or `S-ON OF V` reads the switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3347QUAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-31 ON STATUS IS S-ON OFF STATUS IS S-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 2.
          88 S-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF S-ON OF V DISPLAY "Q1-TRUE" ELSE DISPLAY "Q1-FALSE".
           IF S-OFF DISPLAY "SW-OFF" ELSE DISPLAY "SW-ON".
           MOVE 1 TO V.
           IF S-ON IN V DISPLAY "Q2-TRUE" ELSE DISPLAY "Q2-FALSE".
           EXIT PROGRAM.
       END PROGRAM PB3347QUAL.
      *>--- test
      *> id: l1m7-implicit-qualifier-ambiguous
      *> rules: [SR-8.4.2.2.1-5]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.2.2.1 SR5 + §2023:8.4.2.1 — an ODO object name that the
      *> implicit qualifiers leave NON-unique within the shared group.
      *> Rule 5: "... the names of any group items superordinate to
      *> both the data-name and the subject of the data description
      *> entry clause are used as implicit qualifiers for the
      *> reference, in addition to any explicit qualifiers needed to
      *> establish uniqueness within that group."
      *> cite.py: OK  §2023:8.4.2.2.1 SR5
      *> §2023:8.4.2.1: "In order to use a resource, a statement shall
      *> contain a reference that uniquely identifies that resource."
      *> cite.py: OK  §2023:8.4.2.1
      *> Both CNTs share only G with T, so the implicit qualifier G
      *> matches both; rule 5 still requires the explicit qualifier (A
      *> or B) that would establish uniqueness within G, and none is
      *> written.  No other exemption (rules 1-4, 6) applies.
      *> Expected: COBOL1639 (undefined-reference: "an unqualified
      *> ambiguity leaves [the name] unidentified").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7IQX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A.
             10 CNT PIC 9.
          05 B.
             10 CNT PIC 9.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO CNT OF A
           MOVE 2 TO CNT OF B
           STOP RUN.
      *>--- test
      *> id: l1m7_implicit_qualifier_odo
      *> rules: [SR-8.4.2.2.1-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.2.2.1 SR5 — implicit qualifiers for a data-name
      *> referenced in a data description entry clause (OCCURS
      *> DEPENDING ON) whose subject shares a group with that name.
      *> Rule 5: "The name is a data-name referenced in a data
      *> description entry clause whose subject is subordinate to the
      *> same group item as that data-name. In this case, the names of
      *> any group items superordinate to both the data-name and the
      *> subject of the data description entry clause are used as
      *> implicit qualifiers for the reference, in addition to any
      *> explicit qualifiers needed to establish uniqueness within that
      *> group."   cite.py: OK  §2023:8.4.2.2.1 SR5
      *> §2023:13.18.38.4 GR8b: with the ODO object in the same group, a
      *> SENDING group uses the occurrences given by the object's value
      *> and a RECEIVING group its maximum length.
      *> cite.py: OK  §2023:13.18.38.4 GR8b
      *> CNT is declared SIX times, so no ODO below could name it
      *> without rule 5.  Each record is first filled at its maximum
      *> (both counts 5, so GR8 b) gives the full length either way),
      *> then the counts are set with FULL explicit qualification, and
      *> the record is MOVEd (sending: current length) to W X(8).
      *> G1 / G2  sibling records; T1's CNT is implicitly CNT OF G1,
      *>          T2's is CNT OF G2.  G1 length 1+2=3: "2AB";
      *>          G2 length 1+3=4: "3VWX".  (G1 using G2's CNT would
      *>          give "2ABC".)
      *> G3       T3 DEPENDING ON CNT OF B: B alone is not unique (H has
      *>          a B too); implicit G3 + explicit B = G3.B.CNT (4).
      *>          Length 1+1+4=6: "14ABCD".  (A.CNT would give "14A".)
      *> H        T4 is in H.B beside H.B.CNT: the groups superordinate
      *>          to both are B and H, so CNT means CNT OF B OF H (1);
      *>          H.A.CNT shares only H and is excluded.  Length
      *>          1+1+1=3: "31A".  (H.A.CNT would give "31ABC".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7IQO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 CNT PIC 9.
          05 T1 PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 G2.
          05 CNT PIC 9.
          05 T2 PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 G3.
          05 A.
             10 CNT PIC 9.
          05 B.
             10 CNT PIC 9.
          05 T3 PIC X OCCURS 1 TO 5 DEPENDING ON CNT OF B.
       01 H.
          05 A.
             10 CNT PIC 9.
          05 B.
             10 CNT PIC 9.
             10 T4 PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO CNT OF G1
           MOVE "5ABCDE" TO G1
           MOVE 2 TO CNT OF G1
           MOVE 5 TO CNT OF G2
           MOVE "5VWXYZ" TO G2
           MOVE 3 TO CNT OF G2
           MOVE 5 TO CNT OF A OF G3 CNT OF B OF G3
           MOVE "55ABCDE" TO G3
           MOVE 1 TO CNT OF A OF G3
           MOVE 4 TO CNT OF B OF G3
           MOVE 5 TO CNT OF A OF H CNT OF B OF H
           MOVE "55ABCDE" TO H
           MOVE 3 TO CNT OF A OF H
           MOVE 1 TO CNT OF B OF H
           MOVE G1 TO W
           DISPLAY "G1=[" W "]"
           MOVE G2 TO W
           DISPLAY "G2=[" W "]"
           MOVE G3 TO W
           DISPLAY "G3=[" W "]"
           MOVE H TO W
           DISPLAY "H=[" W "]"
           GOBACK.
       END PROGRAM L1M7IQO.
      *>--- test
      *> id: l1m7_implicit_qualifier_same_as
      *> rules: [SR-8.4.2.2.1-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.2.2.1 SR5 — implicit qualifiers for the data-name
      *> of a SAME AS clause whose subject shares a group with it.
      *> Rule 5: "The name is a data-name referenced in a data
      *> description entry clause whose subject is subordinate to the
      *> same group item as that data-name. In this case, the names of
      *> any group items superordinate to both the data-name and the
      *> subject of the data description entry clause are used as
      *> implicit qualifiers for the reference, in addition to any
      *> explicit qualifiers needed to establish uniqueness within that
      *> group."   cite.py: OK  §2023:8.4.2.2.1 SR5
      *> §2023:13.18.49.4 GR1: "The effect of the SAME AS clause is as though
      *> the data description identified by data-name-1 had been coded
      *> in place of the SAME AS clause" — so U takes S's PICTURE.
      *> cite.py: OK  §2023:13.18.49.4 GR1
      *> S is declared twice (X(3) in S1, X(5) in S2).  U OF S1 names
      *> S with implicit qualifier S1, so U OF S1 is X(3); U OF S2 is
      *> X(5).  MOVE "ABCDEFG" truncates on the right to each size.
      *> S (elementary, no OCCURS) satisfies §2023:13.18.49.3 SR1/SR5/SR7.
      *> EXPECTED:  S1-U=[ABC]   S2-U=[ABCDE]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7IQS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1.
          05 S PIC X(3).
          05 U SAME AS S.
       01 S2.
          05 S PIC X(5).
          05 U SAME AS S.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFG" TO U OF S1
           MOVE "ABCDEFG" TO U OF S2
           DISPLAY "S1-U=[" U OF S1 "]"
           DISPLAY "S2-U=[" U OF S2 "]"
           GOBACK.
       END PROGRAM L1M7IQS.
      *>--- test
      *> id: pb5165_implicit_qualifier_entry_clauses_2002
      *> rules: [SR-8.4.2.2.1-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5165 - from COBOL-2002 a data-name referenced in a data
      *> description entry clause takes the groups above the clause's subject as
      *> implicit qualifiers: §2002:F.2, item 67 (cite.py --check OK): "Data-names
      *> referenced in a data description entry need not be qualified when they
      *> are defined in the same group as the subject of the entry", §2023:8.4.2.2.1
      *> rule 5. The three clauses below each name a data-name that is declared
      *> twice in the program and once in the subject's own record. At COBOL-85
      *> §1985:IV.4.3.8.1 SR3 allows that only for redefinition, so each is
      *> COBOL1639 there (pb5165-odo-duplicate-name-1985 and its two siblings).
      *> DERIVATION: (1) CNT of OCCURS DEPENDING ON is R1's CNT (value 2), not R2's
      *> (4): R1 is CNT and 2 occurrences, so FUNCTION LENGTH (R1) is 3.
      *> (2) the key K of TK is TK's own K, not R4's: the table holds 1A 2B 3C
      *> in ascending key order, K OF TK (I3) = 2 holds for the second element,
      *> whose V is B. (3) XY RENAMES X THRU Y names R5's X and Y (R6, which follows,
      *> has its own), so XY after MOVE "PQR" TO R5 is PQ.
      *> Fails if: any clause is refused, or takes the other record's item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5165OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  CNT PIC 9 VALUE 2.
           05  T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01  R2.
           05  CNT PIC 9 VALUE 4.
       01  R3.
           05  TK OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I3.
               10  K PIC 9.
               10  V PIC X.
       01  R4.
           05  K PIC 9.
       01  R5.
           05  X PIC X.
           05  Y PIC X.
           05  Z PIC X.
       66  XY RENAMES X THRU Y.
       01  R6.
           05  X PIC X.
           05  Y PIC X.
       01  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION LENGTH (R1) TO N.
           DISPLAY N.
           MOVE "1A2B3C" TO R3.
           SEARCH ALL TK
               AT END DISPLAY "NOT FOUND"
               WHEN K OF TK (I3) = 2 DISPLAY V OF TK (I3).
           MOVE "PQR" TO R5.
           DISPLAY XY.
           GOBACK.
       END PROGRAM PB5165OK.
      *>--- test
      *> id: pb466_procedure_name_uniqueness
      *> rules: [SR-8.4.2.2.1-6, SR-8.4.2.2.3-7]
      *> accept: [85]
      *>---
      *> kb/Work PB466 - the LEGAL side of procedure-name uniqueness, pinned so that a later "make resolution
      *> more forgiving" edit cannot pass. Every reference below is to a spelling the program declares more
      *> than once, and every one of them is conforming: the standard does not forbid the duplication, it
      *> requires that a REFERENCE to it be unambiguous, and there are exactly two ways to be.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 8.4.2.2.1     - "Identical user-defined names may be specified in a source unit; however, uniqueness
      *>                  shall be established through qualification for each user-defined name explicitly
      *>                  referenced, except as specified in rules 2 through 6."
      *> 8.4.2.2.2 fmt 4 - a paragraph-name is qualified by IN/OF section-name. PERFORM COMMON-P IN S-ONE
      *>                  therefore reaches S-ONE's copy and PERFORM COMMON-P IN S-TWO reaches S-TWO's; the
      *>                  final GO TO TAIL-P IN S-TWO likewise reaches S-TWO's, so TAIL-ONE never prints.
      *> 8.4.2.2.1 r6  - "The name is a paragraph-name and the section containing the reference also contains
      *>                  the named paragraph" - so the UNQUALIFIED PERFORM COMMON-P written inside S-ONE
      *>                  resolves to S-ONE's copy, and the identical statement inside S-TWO resolves to
      *>                  S-TWO's. The two identical sentences deliberately print DIFFERENT lines: that is the
      *>                  whole content of rule 6, and a resolver that answered "the first definition in the
      *>                  program" for both would print ONE twice.
      *> 8.4.2.2.3 SR7 - "IF EXPLICITLY REFERENCED, a paragraph-name shall not be duplicated within a section."
      *>                  UNREF-DUP is declared twice inside S-ONE and once more in S-TWO and is referenced
      *>                  NOWHERE, so the condition SR7 states is not met and the program is conforming. This
      *>                  is why the uniqueness checks live at the reference and not at the declaration; the
      *>                  negative twin is conformance:cases/8.4.2.2-Qualification/pb466-paragraph-name-duplicated-in-section.
      *> 14.9.28.4 GR5 - each out-of-line PERFORM returns after its range, so PERFORM RULE6-ONE runs that one
      *>                  paragraph and the nested PERFORM COMMON-P inside it is a disjoint range (GR2's
      *>                  undefined case is OVERLAPPING ranges, which these are not).
      *> Run at --std 85, the earliest supported edition: 8.4.2.2 is unchanged across all four, so one witness
      *> at the earliest covers them (the version matrix covers the gating).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466UNIQ85.
       PROCEDURE DIVISION.
       S-DRIVER SECTION.
       P-DRIVE.
           DISPLAY "START".
           PERFORM COMMON-P IN S-ONE.
           PERFORM COMMON-P IN S-TWO.
           PERFORM RULE6-ONE.
           PERFORM RULE6-TWO.
           DISPLAY "END".
           GO TO TAIL-P IN S-TWO.
       S-ONE SECTION.
       COMMON-P.
           DISPLAY "ONE".
       RULE6-ONE.
           DISPLAY "R6-ONE".
           PERFORM COMMON-P.
       TAIL-P.
           DISPLAY "TAIL-ONE-MUST-NOT".
           EXIT PROGRAM.
       UNREF-DUP.
           DISPLAY "UNREF-ONE-MUST-NOT".
       UNREF-DUP.
           DISPLAY "UNREF-ONE-AGAIN-MUST-NOT".
       S-TWO SECTION.
       COMMON-P.
           DISPLAY "TWO".
       RULE6-TWO.
           DISPLAY "R6-TWO".
           PERFORM COMMON-P.
       TAIL-P.
           DISPLAY "TAIL-TWO".
           EXIT PROGRAM.
       UNREF-DUP.
           DISPLAY "UNREF-TWO-MUST-NOT".
       END PROGRAM PB466UNIQ85.
      *>--- test
      *> id: pb5775-move-homonym
      *> rules: [SR-8.4.2.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §2023:8.4.2.2.3 SR1 (cite.py: OK): "uniqueness shall be
      *> established through a sequence of qualifiers that precludes any
      *> ambiguity of reference". Working-Storage DA and report group DA are two
      *> declarations of one user-defined name, and MOVE "Z" TO DA
      *> names it unqualified: refused; DA OF R1 is the report entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m4m.rpt".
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
           MOVE "Z" TO DA.
           DISPLAY "DA=" DA.
           STOP RUN.
      *>--- test
      *> id: qualified_unique_match
      *> rules: [SR-8.4.2.2.3-2, SR-8.4.2.2.3-3, FMT-8.4.2.2.2, 1985-SR-IV.4.3.8.1-L2.2, 1985-SR-IV.4.3.8.1-L2.3, 1985-SR-IV.4.3.8.1-L2.4, 1985-SR-IV.4.3.8.1-L2.5, 1985-SR-IV.4.3.8.5.3-1]
      *> accept: [85]
      *>---
      *> kb/Work R31 - the 8.4.2.2.1 uniqueness is of the qualified MATCH, never of a qualifier
      *> name in isolation: two groups each declare an X, exactly one X holds a Z, so Z IN X is a
      *> UNIQUE reference and legal ("All available qualifiers need not be specified so long as
      *> uniqueness is established"). The old walk resolved the qualifier X first, failed on its
      *> ambiguity, and rejected this - GnuCOBOL's own syn_definition "Unique reference with
      *> ambiguous qualifiers" case, caught by the differential when R30 made the failure loud.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALMATCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
         02 X.
           03 Y PIC X VALUE "Y".
       01 G2.
         02 X.
           03 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY Z IN X.
           DISPLAY Y OF X.
           DISPLAY Z IN X IN G2.
           EXIT PROGRAM.
       END PROGRAM QUALMATCH.
      *>--- test
      *> id: pb567_condition_name_qualification
      *> rules: [SR-8.4.2.2.3-2, SR-8.4.2.2.3-3, SR-8.4.2.2.3-4, SR-8.4.2.2.3-5, SR-8.4.4.3-2, SR-13.16.3-23, FMT-8.4.2.2.2, 1985-SR-IV.4.3.8.1-L2.2, 1985-SR-IV.4.3.8.1-L2.3, 1985-SR-IV.4.3.8.1-L2.4, 1985-SR-IV.4.3.8.1-L2.5, 1985-SR-IV.4.3.8.5.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB567 - the POSITIVE side of 13.16.3 SR23 ("Each
      *> condition-name is subordinate to the data-name with which it is
      *> associated") with 8.4.2.2.3 SR4/SR5: a condition-name qualifies
      *> by its conditional variable and any name that variable may be
      *> qualified by, innermost first; 8.4.2.2.2 Format 2 ends in
      *> [ file-name-1 ], so its record's FILE qualifies it too.
      *> Two IS-A entries: under S OF G1 (S = "A") and S OF G2 (S = "B").
      *> Q1 IS-A OF S OF G1 - full qualification            -> T
      *> Q2 IS-A OF G1 - a NON-immediate ancestor (gap)     -> T
      *> Q3 IS-A OF S OF G2 - the other variable, "B"       -> F
      *> Q4 IS-A IN G2 - IN = OF (SR3)                      -> F
      *> Q5 IS-X OF M OF G3 - three-deep, middle qualifier  -> T
      *> Q6 FA-OK OF FR OF FA-FILE - the FILE qualifier     -> T
      *> Q7 FA-OK OF FA-FILE - the file alone               -> T
      *> Q8 SET IS-A OF G2 TO TRUE then S OF G2             -> A
      *> Before this the file-name leg did not resolve: the condition-name
      *> qualifier walk was a private copy with no file-name arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB567CNQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA-FILE ASSIGN TO "PB567FA.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FA-FILE.
       01 FR.
          05 FA-CODE PIC X.
             88 FA-OK VALUE "Y".
       WORKING-STORAGE SECTION.
       01 G1.
          05 S PIC X VALUE "A".
             88 IS-A VALUE "A".
       01 G2.
          05 S PIC X VALUE "B".
             88 IS-A VALUE "A".
       01 G3.
          05 M.
             10 X PIC X VALUE "X".
                88 IS-X VALUE "X".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "Y" TO FA-CODE
           IF IS-A OF S OF G1 DISPLAY "Q1=T" ELSE DISPLAY "Q1=F".
           IF IS-A OF G1 DISPLAY "Q2=T" ELSE DISPLAY "Q2=F".
           IF IS-A OF S OF G2 DISPLAY "Q3=T" ELSE DISPLAY "Q3=F".
           IF IS-A IN G2 DISPLAY "Q4=T" ELSE DISPLAY "Q4=F".
           IF IS-X OF M OF G3 DISPLAY "Q5=T" ELSE DISPLAY "Q5=F".
           IF FA-OK OF FR OF FA-FILE DISPLAY "Q6=T"
               ELSE DISPLAY "Q6=F".
           IF FA-OK OF FA-FILE DISPLAY "Q7=T" ELSE DISPLAY "Q7=F".
           SET IS-A OF G2 TO TRUE
           DISPLAY "Q8=" S OF G2
           EXIT PROGRAM.
       END PROGRAM PB567CNQ.
      *>--- test
      *> id: pb1454_sum_counter_group_qualifier
      *> rules: [SR-8.4.2.2.3-2, SR-8.4.2.2.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1454 - a report-section SUM counter is qualified by the report group entries above it and by its
      *> report-name. ISO/IEC 1989:2023 section 8.4.2.2.3 SR4: "Each data-name-2 shall be the name associated with
      *> a level number to which the item being qualified is subordinate."
      *>   cite.py: OK  8.4.2.2.3 4)  (Syntax rules)
      *> SR2: "if there is more than one combination of qualifiers that ensures uniqueness, then any such set may
      *> be used."
      *>   cite.py: OK  8.4.2.2.3 2)  (Syntax rules)
      *> Section 13.18.54.4 GR5: "If a data-name immediately follows the level number in the entry containing the
      *> SUM clause, the data-name is the name of the sum counter, not the name of the associated printable item".
      *>   cite.py: OK  13.18.54.4 5)  (General rules)
      *>
      *> DERIVATION. WX is 7. R1 is generated for D1 twice, so each of its counters that sums WX UPON D1 holds 14
      *> before TERMINATE resets it: CF1's TOT1 and TOT2 (PIC 99, shown 14) and the report footing's TOT1
      *> (PIC 999, shown 014). R2 is generated for D2 once, so its CF2.TOT1 holds 07. SR4 makes every named level
      *> above a counter a qualifier, so TOT1 OF CF1 and TOT1 OF RF1 name DIFFERENT counters of one report (the bare
      *> TOT1 would be ambiguous), TOT2 OF CF1 OF R1 uses the group and the report together, and TOT1 IN R2 still
      *> reaches the only counter of that name in R2. Before the fix, every form with a group qualifier was refused.
      *> A sum counter is a signed USAGE DISPLAY item (docs/CONFORMANCE.md A.4.11, kb/Work PB1943: 13.18.54.4 GR1
      *> gives it no usage and a sign), so DISPLAY shows the digits with the operational sign on the last one, as
      *> for any signed DISPLAY item: positive 14 is "1D", 014 is "01D" and 07 is "0G" in the default IBM
      *> overpunch convention (--sign-encoding ibm); the values are the derivation's 14, 014 and 07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1454Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1454a.txt".
           SELECT PRT2 ASSIGN TO "pb1454b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WX PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20 LINES FOOTING 18.
       01  D1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 99 SOURCE WX.
       01  CF1 TYPE CF FINAL.
           02 LINE PLUS 1.
              03 TOT1 COLUMN 1 PIC 99 SUM WX UPON D1.
              03 TOT2 COLUMN 5 PIC 99 SUM WX UPON D1.
       01  RF1 TYPE REPORT FOOTING.
           02 LINE PLUS 1.
              03 TOT1 COLUMN 1 PIC 999 SUM WX UPON D1.
       RD  R2 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D2 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC 99 SOURCE WX.
       01  CF2 TYPE CF FINAL.
           02 LINE PLUS 1.
              03 TOT1 COLUMN 1 PIC 99 SUM WX UPON D2.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT PRT PRT2.
           INITIATE R1 R2.
           GENERATE D1.
           GENERATE D1.
           GENERATE D2.
           DISPLAY "A=" TOT2 " " TOT2 IN R1 " " TOT2 OF CF1
               " " TOT2 OF CF1 OF R1.
           DISPLAY "B=" TOT1 OF CF1 " " TOT1 OF RF1 " "
               TOT1 OF CF1 OF R1 " " TOT1 OF RF1 OF R1.
           DISPLAY "C=" TOT1 OF CF2 " " TOT1 OF CF2 OF R2
               " " TOT1 IN R2.
           TERMINATE R1 R2.
           CLOSE PRT PRT2.
           GOBACK.
       END PROGRAM PB1454Q.
      *>--- test
      *> id: pb4305-qualified-index-name-at-85
      *> rules: [SR-8.4.2.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_qualified_index_name_2002. COBOL-85 did not allow an
      *>   index-name to be qualified (2002 Annex F.2 item 108).
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NQX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
           05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX OF T TO 2
           STOP RUN.
      *>--- test
      *> id: pb4305_qualified_index_name_2002
      *> rules: [SR-8.4.2.2.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 8.4.2.2.3 SR6: "The qualification of an
      *>   index-name may include the name of the table with which the
      *>   index-name is associated" (2002 Annex F.2 item 108). IX OF T
      *>   is set to 2, so E (IX) is the second of "ABC". Expected:
      *>   "B". It fails if the qualified index-name is refused or
      *>   resolves elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305QX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
           05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX OF T TO 2
           DISPLAY E (IX)
           GOBACK.
       END PROGRAM PB4305QX.
