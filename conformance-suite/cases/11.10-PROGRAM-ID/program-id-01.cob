      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6587-prototype-below-2002
      *> rules: [FMT-11.10.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6587 - PROGRAM-ID ... IS PROTOTYPE (the second
      *>   general format of the PROGRAM-ID paragraph) is a 2002
      *>   construct. At --std 85 the edition gate refuses it
      *>   (COBOL0900) and that is the ONE verdict: the prototype body
      *>   screen (COBOL2272) and the source-unit shape screen
      *>   (COBOL2274, which cites the 1985 END PROGRAM header rule)
      *>   are not asked of a unit kind the edition does not have.
      *>   The one-verdict half is asserted by
      *>   PrototypeUnitRulesTests.PrototypeBelowItsIntroduction_DrawsTheGateAlone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6587PR IS PROTOTYPE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: l1c21_common_program_visibility
      *> rules: [GR-11.10.4-2, 1985-GR-X.3.1.4-2]
      *> accept: [85]
      *>---
      *> ISO §2023:11.10.4 GR2 — a COMMON program is callable beyond parent
      *> "The COMMON clause specifies that the program is common. A
      *> common program is contained within another program but may be
      *> called from programs other than that containing it as stated
      *> in 8.4.6, Scope of names."
      *>   cite.py --check 11.10.4 -> OK  §2023:11.10.4 GR2  (General rules)
      *> The scope rules it defers to:
      *>   §2023:8.4.6.3 SR2 a COMMON program directly contained in P "may be
      *>   referenced only by statements included in that containing
      *>   program and any programs directly or indirectly contained
      *>   within that containing program" (except itself and its own
      *>   containees unless recursive — not exercised here).
      *>   cite.py --check 8.4.6.3 -> OK  §2023:8.4.6.3 SR2  (Scope of
      *>   program-names)
      *>   §2023:8.4.6.3 SR1 a NON-common program directly contained in P
      *>   "may be referenced only by statements included in that
      *>   containing program or, if the program possesses the
      *>   recursive attribute, in the program itself."
      *>   cite.py --check 8.4.6.3 -> OK  §2023:8.4.6.3 SR1  (Scope of
      *>   program-names)
      *>   §2023:14.9.4.4 GR3b "If the program cannot be located ... the
      *>   EC-PROGRAM-NOT-FOUND exception condition is set to exist" and
      *>   the call is not successful -> the ON EXCEPTION phrase runs.
      *>   cite.py --check 14.9.4.4 -> OK  §2023:14.9.4.4 GR3  (General rules)
      *> Structure: L1C21B contains L1C21C (COMMON), L1C21N (not
      *> common) and L1C21S (not common); L1C21S contains L1C21T.
      *> L1C21C is not INITIAL, so its counter keeps its last-used
      *> value between calls (§2023:8.6.6).
      *> Expected output, derived:
      *>   "B START"            — first statement of L1C21B.
      *>   "C RUNS 1"           — B calls C: B is C's container.
      *>   "N RUNS"             — B calls N: B is N's containing program
      *>                          (§2023:8.4.6.3 SR1, so N is visible to B.
      *>   "C RUNS 2"           — S calls C: S is a sibling, not C's
      *>                          container; GR2 / §2023:8.4.6.3 SR2 make the
      *>                          COMMON program visible to it.
      *>   "S: N NOT VISIBLE"   — S calls N: N is not common, S is not
      *>                          its container, so N cannot be located
      *>                          -> EC-PROGRAM-NOT-FOUND
      *>                          -> ON EXCEPTION.
      *>   "C RUNS 3"           — T (INDIRECTLY contained in B) calls C:
      *>                          still within §2023:8.4.6.3 SR2's scope.
      *>   "B END"              — back in B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "B START"
           CALL "L1C21C"
           CALL "L1C21N"
           CALL "L1C21S"
           DISPLAY "B END"
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21C IS COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "C RUNS " CNT-E
           EXIT PROGRAM.
       END PROGRAM L1C21C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N RUNS"
           EXIT PROGRAM.
       END PROGRAM L1C21N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21S.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21C"
           CALL "L1C21N"
               ON EXCEPTION DISPLAY "S: N NOT VISIBLE"
               NOT ON EXCEPTION DISPLAY "S: N CALLED"
           END-CALL
           CALL "L1C21T"
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21C"
               ON EXCEPTION DISPLAY "T: C NOT VISIBLE"
           END-CALL
           EXIT PROGRAM.
       END PROGRAM L1C21T.
       END PROGRAM L1C21S.
       END PROGRAM L1C21B.
      *>--- test
      *> id: l1c21_initial_program_state
      *> rules: [GR-11.10.4-3, 1985-GR-X.2.4.2-4, 1985-GR-X.3.1.4-3]
      *> accept: [85]
      *>---
      *> ISO §2023:11.10.4 GR3 — INITIAL program and its containees restart
      *> "The INITIAL clause specifies that the program is initial
      *> program. When an initial program is activated, the data items
      *> and file connectors contained in it and any program contained
      *> within it are set to their initial states."
      *>   cite.py --check 11.10.4 -> OK  §2023:11.10.4 GR3  (General rules)
      *> What "initial state" means, §2023:14.6.2.3.2:
      *>   2) static data is placed in the initial state "The first time
      *>   the program in which it is described is activated after the
      *>   execution of an activating statement referencing a program
      *>   that possesses the initial attribute and directly or
      *>   indirectly contains the program."
      *>   cite.py --check 14.6.2.3.2 -> OK  §2023:14.6.2.3.2 2)  (Initial
      *>   state)
      *>   3) "The function, method, or program's internal file
      *>   connectors are initialized by setting them to not be in any
      *>   open mode."
      *>   cite.py --check 14.6.2.3.2 -> OK  §2023:14.6.2.3.2 3)  (Initial
      *>   state)
      *> Control: §2023:8.6.6 "If neither the INITIAL nor RECURSIVE clause is
      *> specified ... the program's data is in the last-used state on
      *> other than the first activation".
      *>   cite.py --check 8.6.6 -> OK  §2023:8.6.6   (Common, initial, and
      *>   recursive attributes)
      *> L1C21D calls, twice: L1C21E (INITIAL; it OPENs OUTPUT its file
      *> and never CLOSEs it, adds 1 to a VALUE 0 counter, then calls
      *> its contained non-initial L1C21F, which adds 1 to its own VALUE
      *> 0 counter), then L1C21G (ordinary, the control).
      *> Expected output, derived:
      *>   "E 1 00" — first activation: counter 0+1; OPEN OUTPUT of a
      *>              not-open connector succeeds, I-O status '00'.
      *>   "F 1"    — F's first activation: 0+1.
      *>   "G 1"    — G's first activation: 0+1.
      *>   "E 1 00" — E is INITIAL: its counter is back to VALUE 0, so
      *>              0+1 = 1 (a last-used state would print 2); its
      *>              file connector is back to not-open, so OPEN
      *>              OUTPUT again gives '00' (a still-open connector
      *>              would give '41', §2023:14.9.27.4 GR2: "If it is open,
      *>              the execution of the OPEN statement is
      *>              unsuccessful and the I-O status ... '41'";
      *>              cite.py --check 14.9.27.4 -> OK  §2023:14.9.27.4 GR2).
      *>   "F 1"    — F is contained in the INITIAL program E, so
      *>              §2023:14.6.2.3.2 2) resets it too: 1, not 2.
      *>   "G 2"    — G is not initial and not contained in E: its
      *>              last-used counter 1 becomes 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21D.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21E"
           CALL "L1C21G"
           CALL "L1C21E"
           CALL "L1C21G"
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21E IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "L1C21E.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS EST.
       DATA DIVISION.
       FILE SECTION.
       FD EF.
       01 EF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ECNT PIC 9 VALUE 0.
       01 EST PIC XX VALUE SPACES.
       01  ECNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO ECNT
           OPEN OUTPUT EF
           MOVE ECNT TO ECNT-E
           DISPLAY "E " ECNT-E " " EST
           CALL "L1C21F"
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FCNT PIC 9 VALUE 0.
       01  FCNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO FCNT
           MOVE FCNT TO FCNT-E
           DISPLAY "F " FCNT-E
           EXIT PROGRAM.
       END PROGRAM L1C21F.
       END PROGRAM L1C21E.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GCNT PIC 9 VALUE 0.
       01  GCNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO GCNT
           MOVE GCNT TO GCNT-E
           DISPLAY "G " GCNT-E
           EXIT PROGRAM.
       END PROGRAM L1C21G.
       END PROGRAM L1C21D.
      *>--- test
      *> id: pb660-duplicate-contained-program-name
      *> rules: [SR-11.10.3-3]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 8.4.6.3 - two programs contained within ONE outermost program share a program-name: "The
      *> names assigned to programs that are contained directly or indirectly within the same outermost program
      *> shall be unique within that outermost program."
      *> This is the CONTAINED half of the pair whose OUTERMOST half is
      *> pb660-duplicate-outermost-externalized-name.cob, and it is a SEPARATE clause and a separate code because a
      *> containee's name is not externalized at all - 8.3.2.2's list item 1 externalizes "program-names of
      *> OUTERMOST programs" - so its uniqueness is scoped to its outermost program, never to the compilation group.
      *> kb/Work PB660 recorded this half as "appears enforced"; RE-MEASURED on 2026-09-22 it was not: the program
      *> below compiled, exited 0 and ran the FIRST containee. The positive control for the same scope is
      *> conformance-suite/cases/_unassigned/pb660_definition_name_scopes.cob, where two DIFFERENT outermost programs each
      *> contain a program of one name and both run - which 8.4.6.3 rules 1 and 2 keep apart at every reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTM.
       PROCEDURE DIVISION.
       MAIN-M.
           CALL "PB660CTD".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTD.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY "C-FIRST".
           EXIT PROGRAM.
       END PROGRAM PB660CTD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB660CTD.
       PROCEDURE DIVISION.
       MAIN-2.
           DISPLAY "C-SECOND".
           EXIT PROGRAM.
       END PROGRAM PB660CTD.
       END PROGRAM PB660CTM.
      *>--- test
      *> id: l1c21-common-outermost-program
      *> rules: [SR-11.10.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:11.10.3 SR4 — COMMON on an OUTERMOST program is illegal
      *> "The COMMON clause may be specified only if the program is
      *> contained within another program."
      *>   cite.py --check 11.10.3 -> OK  §2023:11.10.3 SR4  (Syntax rules)
      *> L1C21J is the outermost program of its compilation group (it
      *> is contained in nothing), yet its PROGRAM-ID says IS COMMON.
      *> Everything else is valid in every edition, so the only reason
      *> to reject is SR4: COBOL0887 ("COMMON may be specified only
      *> in a CONTAINED program"). Its contained program L1C21K, which
      *> MAY be COMMON, is present to show that the diagnostic keys on
      *> containment and not on the clause itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21J IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1C21K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21K IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "K"
           EXIT PROGRAM.
       END PROGRAM L1C21K.
       END PROGRAM L1C21J.
