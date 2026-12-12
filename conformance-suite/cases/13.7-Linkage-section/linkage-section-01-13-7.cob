      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c17_linkage_based_access
      *> rules: [GR-13.7.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.7.4 GR1 — a BASED linkage item is accessed per 13.18.5
      *> "The access to a based data item is described in 13.18.5,
      *>  BASED clause."
      *> cite.py --check 13.7.4 "The access to a based data item is
      *>   described in 13.18.5, BASED clause." -> OK §2023:13.7.4 GR1
      *> cite.py --check 13.7.3 "A based data item may be referenced as
      *>   described in 13.18.5, BASED clause" -> OK §2023:13.7.3 SR4
      *> cite.py --check 13.18.5.4 "The implicit data-address pointer
      *>   has an initial value of NULL." -> OK §2023:13.18.5.4 GR2
      *> cite.py --check 8.6.5 "An association is established linking
      *>   the based entry to actual data when its implicit data-address
      *>   pointer is assigned the address of an existing data item or
      *>   assigned the address of storage obtained with an ALLOCATE
      *>   statement." -> OK §2023:8.6.5
      *> cite.py --check 14.9.3.4 "if data-name-1 is specified, the
      *>   address of the based data item referenced by data-name-1 is
      *>   set to the address of that storage." -> OK §2023:14.9.3.4 GR4
      *> The rule delegates: a LINKAGE item with BASED is NOT reached
      *> through a formal-parameter correspondence (this main program
      *> has no USING at all - legal, §2023:13.7.3 SR4's based exemption)
      *> but through its implicit data-address pointer.
      *>
      *> DERIVED OUTPUT:
      *>   Y-INIT=NULL  §2023:13.18.5.4 GR2: the pointer starts as NULL.
      *>   Y=ABC        after SET ADDRESS OF L-Y TO ADDRESS OF W-ONE the
      *>                based item IS W-ONE's storage (§2023:8.6.5).
      *>   W=XYZ        so a MOVE into L-Y changes W-ONE.
      *>   Y=DEF        SET to ADDRESS OF W-TWO re-associates L-Y.
      *>   Y-OFF=NULL   SET ADDRESS OF L-Y TO NULL ends the association.
      *>   X=QR42       ALLOCATE L-X (§2023:14.9.3.4 GR4b) gives it fresh
      *>                storage; its subordinates are then usable.
      *>   X-ADDR=SET   and its address is no longer NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ONE PIC X(3) VALUE "ABC".
       01 W-TWO PIC X(3) VALUE "DEF".
       LINKAGE SECTION.
       01 L-Y PIC X(3) BASED.
       01 L-X BASED.
          05 L-X1 PIC XX.
          05 L-X2 PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           IF ADDRESS OF L-Y = NULL
               DISPLAY "Y-INIT=NULL"
           ELSE
               DISPLAY "Y-INIT=SET"
           END-IF.
           SET ADDRESS OF L-Y TO ADDRESS OF W-ONE.
           DISPLAY "Y=" L-Y.
           MOVE "XYZ" TO L-Y.
           DISPLAY "W=" W-ONE.
           SET ADDRESS OF L-Y TO ADDRESS OF W-TWO.
           DISPLAY "Y=" L-Y.
           SET ADDRESS OF L-Y TO NULL.
           IF ADDRESS OF L-Y = NULL
               DISPLAY "Y-OFF=NULL"
           ELSE
               DISPLAY "Y-OFF=SET"
           END-IF.
           ALLOCATE L-X.
           MOVE "QR" TO L-X1.
           MOVE 42 TO L-X2.
           DISPLAY "X=" L-X.
           IF ADDRESS OF L-X NOT = NULL
               DISPLAY "X-ADDR=SET"
           ELSE
               DISPLAY "X-ADDR=NULL"
           END-IF.
           GOBACK.
       END PROGRAM L1C17L.
      *>--- test
      *> id: l1c17_linkage_index_separate
      *> rules: [GR-13.7.4-2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.7.4 GR2 — linkage correspondence; index-names separate
      *> "The mechanism by which a correspondence is established between
      *>  the formal parameters and returning items described in the
      *>  linkage section and data items described in the activating
      *>  element is described in 14.2.3, General rules of the procedure
      *>  division. In the case of index-names, no such correspondence
      *>  is established and index-names in the activated and
      *>  activating source elements always refer to separate indices."
      *> cite.py --check 13.7.4 "index-names in the activated and
      *>   activating source elements always refer to separate indices"
      *>   -> OK §2023:13.7.4 GR2
      *> The caller passes table W-T (BY REFERENCE, the default) whose
      *> index is W-IX; the callee describes the same table as L-T with
      *> its OWN index L-IX.  The data item corresponds (the callee's
      *> store reaches the caller); the index-names do not.
      *>
      *> DERIVED OUTPUT:
      *>   CALLEE=E       callee: SET L-IX TO 5, L-E (L-IX) = "E" - the
      *>                  callee's index addresses the passed data.
      *>   CALLER-IX=C    back in the caller W-IX is still 3 (set before
      *>                  the CALL), so W-E (W-IX) = "C".  Had the
      *>                  indices been shared it would read "E".
      *>   CALLER-5=Z     the callee's MOVE "Z" TO L-E (L-IX) reached
      *>                  the caller's element 5: the data correspond.
      *>   CALLEE2=B      second CALL: the callee SETs L-IX TO 2 on its
      *>                  own; the caller's SET W-IX TO 4 in between
      *>                  does not affect it.
      *>   CALLER-IX2=D   W-IX = 4 -> "D", unaffected by the callee.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 5 TIMES INDEXED BY W-IX.
       01 W-STEP PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDE" TO W-T.
           SET W-IX TO 3.
           CALL "L1C17N" USING W-T W-STEP.
           DISPLAY "CALLER-IX=" W-E (W-IX).
           DISPLAY "CALLER-5=" W-E (5).
           SET W-IX TO 4.
           MOVE 2 TO W-STEP.
           CALL "L1C17N" USING W-T W-STEP.
           DISPLAY "CALLER-IX2=" W-E (W-IX).
           EXIT PROGRAM.
       END PROGRAM L1C17M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C17N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T.
          05 L-E PIC X OCCURS 5 TIMES INDEXED BY L-IX.
       01 L-STEP PIC 9.
       PROCEDURE DIVISION USING L-T L-STEP.
       P.
           IF L-STEP = 1
               SET L-IX TO 5
               DISPLAY "CALLEE=" L-E (L-IX)
               MOVE "Z" TO L-E (L-IX)
           ELSE
               SET L-IX TO 2
               DISPLAY "CALLEE2=" L-E (L-IX)
           END-IF.
           EXIT PROGRAM.
       END PROGRAM L1C17N.
      *>--- test
      *> id: pb1249_linkage_referenceable_legs
      *> rules: [SR-13.7.3-4]
      *> accept: [85]
      *>---
      *> ISO 13.7.3 SR4 a)-e): every linkage item the procedure division MAY reference.
      *> SR4: "a data item defined in the linkage section of a source element may be
      *>   referenced within the procedure division of that source element if, and only
      *>   if, it satisfies one of the following conditions: a) It is an operand of the
      *>   USING phrase or the RETURNING phrase of the procedure division header. b) It
      *>   is subordinate to an operand of the USING phrase ... c) It is defined with a
      *>   REDEFINES or RENAMES clause, the object of which satisfies one of the above
      *>   conditions. d) It is subordinate to any item that satisfies the condition in
      *>   subrule c. e) It is a condition-name or index-name associated with a data
      *>   item that satisfies one of the above conditions."
      *>   cite.py --check 13.7.3 -> OK 13.7.3 4)
      *> Each leg below is referenced (a negative twin per leg is in negative/pb1249-*):
      *>   a) L-A (USING operand)         b) L-G1, L-GT (under USING operand L-G)
      *>   c) L-A2 REDEFINES L-A, L-REN RENAMES L-G1 THRU L-G2
      *>   d) L-GR1 (under L-GR, which REDEFINES L-G)
      *>   e) L-A-ON (condition-name of L-A), L-GIX (index-name of L-GT)
      *> DERIVATION: the caller passes A = 0007 and G = "ABCDEFGH" + "QQ".
      *>   L-A-ON (VALUE 7) is true => ON; L-A2 is L-A's storage => 0007; L-G1 => ABCD;
      *>   L-REN spans L-G1 thru L-G2 => ABCDEFGH; L-GR1 is L-G's storage => ABCDEFGH;
      *>   SET L-GIX TO 2 selects the second L-GT element => Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       01  G.
           05  G1  PIC X(4) VALUE "ABCD".
           05  G2  PIC X(4) VALUE "EFGH".
           05  GT  PIC X OCCURS 2 VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249B" USING A G.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249B.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
           88  L-A-ON VALUE 7.
       01  L-A2    REDEFINES L-A PIC X(4).
       01  L-G.
           05  L-G1 PIC X(4).
           05  L-G2 PIC X(4).
           05  L-GT PIC X OCCURS 2 INDEXED BY L-GIX.
       66  L-REN   RENAMES L-G1 THRU L-G2.
       01  L-GR    REDEFINES L-G.
           05  L-GR1 PIC X(8).
       PROCEDURE DIVISION USING L-A L-G.
       SUB-P.
           IF L-A-ON DISPLAY "ON".
           DISPLAY L-A2.
           DISPLAY L-G1.
           DISPLAY L-REN.
           DISPLAY L-GR1.
           SET L-GIX TO 2.
           DISPLAY L-GT (L-GIX).
           EXIT PROGRAM.
       END PROGRAM PB1249B.
       END PROGRAM PB1249A.
      *>--- test
      *> id: pb5846-sr4-linkage-refmod-not-referenceable
      *> rules: [SR-13.7.3-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4 (cite.py --check: OK): Linkage items may be
      *> referenced within the Procedure Division "if, and only if"
      *> they meet the rule's legs; §2023:13.7.3 SR4 is the same rule.
      *> L2 is in no leg (it is no USING operand, no subordinate of
      *> one, no redefinition or renaming of one), and a data-name
      *> written as a reference-modification position is a reference
      *> within the Procedure Division, so the program is refused with
      *> COBOL2746 as `DISPLAY L2-N` is (kb/Work PB5846). The control,
      *> pb5846-sr4-linkage-using-operand-position, names L2 in USING
      *> and is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846XR" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
           DISPLAY L1 (L2-N:1).
           EXIT PROGRAM.
       END PROGRAM PB5846XR.
       END PROGRAM PB5846XB.
      *>--- test
      *> id: pb5846-sr4-linkage-subscript-not-referenceable
      *> rules: [SR-13.7.3-4]
      *> portable: unverified
      *>---
      *> §1985:X.5.1 GR4 (cite.py --check: OK): Linkage items may be
      *> referenced within the Procedure Division "if, and only if"
      *> they meet the rule's legs; §2023:13.7.3 SR4 is the same rule.
      *> L2 is in no leg (it is no USING operand, no subordinate of
      *> one, no redefinition or renaming of one), and a data-name
      *> written as a subscript is a reference within the Procedure
      *> Division, so the program is refused with COBOL2746 as `DISPLAY
      *> L2-N` is (kb/Work PB5846). The control, pb5846-sr4-linkage-
      *> using-operand-position, names L2 in USING and is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           CALL "PB5846XS" USING W-T.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1.
       P1.
           DISPLAY L1-E (L2-N).
           EXIT PROGRAM.
       END PROGRAM PB5846XS.
       END PROGRAM PB5846XA.
      *>--- test
      *> id: pb5846-sr4-linkage-using-operand-position
      *> rules: [SR-13.7.3-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> The control of pb5846-sr4-linkage-subscript-not-referenceable
      *> and pb5846-sr4-linkage-refmod-not-referenceable: L2 is an
      *> operand of the USING phrase (§1985:X.5.1 GR4 leg a), so its
      *> item is legal as a subscript and as a reference-modification
      *> position. W-G holds "ABC" and 2, so L1-E (L2-N) is the second
      *> occurrence, "B", and L1 (L2-N:1) is the second character, "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T.
          05 W-E PIC X OCCURS 3 TIMES.
       01 W-G.
          05 W-N PIC 9.
       PROCEDURE DIVISION.
       P0.
           MOVE "ABC" TO W-T.
           MOVE 2 TO W-N.
           CALL "PB5846XCS" USING W-T W-G.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5846XCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1.
          05 L1-E PIC X OCCURS 3 TIMES.
       01 L2.
          05 L2-N PIC 9.
       PROCEDURE DIVISION USING L1 L2.
       P1.
           DISPLAY "SUB " L1-E (L2-N).
           DISPLAY "REF " L1 (L2-N:1).
           EXIT PROGRAM.
       END PROGRAM PB5846XCS.
       END PROGRAM PB5846XC.
      *>--- test
      *> id: pb5932-sr4-linkage-function-pointer-not-referenceable
      *> rules: [SR-13.7.3-4]
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR4 (cite.py --check: OK): a linkage item "may be
      *> referenced within the procedure division of that source element
      *> if, and only if" it meets one of the rule's legs. L-FP is no
      *> USING operand and not BASED, and function-pointer-name-1 of a
      *> function-identifier names a data item (§2023:8.4.3.2.3 SR4,
      *> "Function-pointer-name-1 shall be defined as a function-pointer
      *> data item"), so FUNCTION L-FP (1) is refused with COBOL2746, as
      *> `SET L-FP TO NULL` is. It compiled clean until kb/Work PB5932's
      *> review of step 6b's remainder slice 1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB5932F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9.
       01  R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
           GOBACK.
       END FUNCTION PB5932F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932FP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION PB5932F1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9.
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO PB5932F1.
       01  L-OK PIC X.
       PROCEDURE DIVISION USING L-OK.
           MOVE FUNCTION L-FP (1) TO X.
           GOBACK.
       END PROGRAM PB5932FP.
      *>--- test
      *> id: pb5932-sr4-linkage-initialize-dynamic-table-not-referenceable
      *> rules: [SR-13.7.3-4]
      *> portable: unverified
      *>---
      *> §2023:13.7.3 SR4 (cite.py --check: OK): a linkage item "may be
      *> referenced within the procedure division of that source element
      *> if, and only if" it meets one of the rule's legs. L-REC is no
      *> USING operand, no redefinition or renaming of one, and not
      *> BASED, so INITIALIZE of L-REC, the group containing its
      *> dynamic-capacity table L-TAB (§2023:14.9.20.4 GR10), is refused
      *> with COBOL2746, as `MOVE SPACES TO L-E (1)` is. (Kb/Work PB5932
      *> wrote this test of the unsubscripted `INITIALIZE L-TAB`, which
      *> §2023:8.4.2.3.3 SR5 refuses on its own: kb/Work PB6598.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932IA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-REC.
           05  L-TAB OCCURS DYNAMIC CAPACITY IN L-CAP.
               10  L-E PIC X(4).
       01  L-OK PIC X.
       PROCEDURE DIVISION USING L-OK.
       P0.
           INITIALIZE L-REC.
           GOBACK.
       END PROGRAM PB5932IA.
      *>--- test
      *> id: pb7006-file-status-linkage-not-referenceable
      *> rules: [SR-13.7.3-4, 1985-GR-X.5.1-4]
      *> portable: unverified
      *>---
      *> kb/Work PB7006. §1985:X.5.1 GR4 (cite.py --check: OK): Linkage
      *> items may be referenced within the Procedure Division "if, and
      *> only if" they meet the rule's legs; §2023:13.7.3 SR4 is the
      *> same rule. LFS is the FILE STATUS item of F1 and is in no leg
      *> (it is no USING operand, no subordinate of one, no redefinition
      *> or renaming of one). §1985:VII.2.5.4 GR1 (cite.py --check: OK)
      *> makes the item "always updated to contain the value of the I-O
      *> status whenever the I-O status is updated", so OPEN F1 and
      *> CLOSE F1 reference it implicitly (§1985:IV.4.4.1: an implicit
      *> reference occurs when the item is referenced by a Procedure
      *> Division statement without being named): the program is
      *> refused with COBOL2746. The control, pb7006-file-status-linkage-
      *> using-operand, names LFS in the USING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7006N.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1R PIC X(4).
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  LFS PIC XX.
       PROCEDURE DIVISION USING L1.
       P1.
           OPEN OUTPUT F1.
           CLOSE F1.
           EXIT PROGRAM.
