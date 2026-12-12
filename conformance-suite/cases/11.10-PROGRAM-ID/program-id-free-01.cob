*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_call_activating_instance_per_activation
*> rules: [GR-11.10.4-4, GR-14.9.4.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.4.4 GR1 — "The instance of the program, function, or method that executes the CALL
      *> statement is the activating runtime element."
      *> (cite.py --check 14.9.4.4 "The instance of the program, function, or method that executes the CALL
      *> statement is the activating runtime element." -> OK, §2023:14.9.4.4 General rules 1.)
      *>
      *> WHAT THE RULE ASSERTS, DERIVED BEFORE MEASURING. The activating runtime element is an INSTANCE,
      *> not a compilation unit. Three consequences follow, and this file pins all three in one run:
      *>   (a) the called program is located in the ACTIVATOR's §2023:8.4.6.3 scope — a contained program is
      *>       reachable from its container's own activation;
      *>   (b) on return, control resumes IN THAT INSTANCE, so the activation's own automatic data
      *>       (LOCAL-STORAGE, §2023:13.6.4 GR1 / §2023:14.6.2.3.2 — allocated per activation) is intact;
      *>   (c) anything that reaches the activating element answers PER ACTIVATION — including the
      *>       container handle through which a CONTAINED callee reads a GLOBAL item of its container
      *>       (§2023:13.18.27.4 GR2). §2023:13.18.27.3 SR1b permits IS GLOBAL on a level-1 entry of the LOCAL-STORAGE
      *>       section, which is the ONE composition that makes (c) observable: the item is per-activation
      *>       AND visible to the containee.
      *>
      *> DERIVED TRACE. L1ACTR is RECURSIVE, so each activation gets its own instance and its own
      *> LOCAL-STORAGE; §2023:11.10.4 GR4 ("the program and any programs contained within it are recursive")
      *> gives L1ACTC the attribute too, so it is likewise per-activation and binds to the container
      *> instance that activated it.
      *>   D=1 tags its frame 11, activates the containee     -> R-ENTER D=1 TAG=11 / C-SEES=11
      *>   D=1 re-enters itself; D=2 tags ITS frame 22        -> R-ENTER D=2 TAG=22 / C-SEES=22
      *>   D=2 resumes after its (skipped) recursion and calls the containee again
      *>                                                      -> R-RESUME D=2 TAG=22 / C-SEES=22
      *>   D=2 returns; control resumes in the D=1 INSTANCE   -> R-RESUME D=1 TAG=11   (leg b)
      *>   D=1 activates the containee once more              -> C-SEES=11             (leg c)
      *> The two failure shapes this discriminates: a registry slot left naming the DEAD depth-2 instance
      *> prints C-SEES=22 on the last line, and a containee whose container handle is bound ONCE at
      *> construction prints C-SEES=11 on the second and third.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CALLACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL "L1ACTR" USING WS-D
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ACTR RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-TAG GLOBAL PIC 9(2) VALUE 0.
       01 LS-NEXT PIC 9.
       LINKAGE SECTION.
       01 LK-D PIC 9.
       PROCEDURE DIVISION USING LK-D.
       P.
           COMPUTE LS-TAG = LK-D * 11
           DISPLAY "R-ENTER D=" LK-D " TAG=" LS-TAG
           CALL "L1ACTC"
           IF LK-D < 2
               COMPUTE LS-NEXT = LK-D + 1
               CALL "L1ACTR" USING LS-NEXT
           END-IF
           DISPLAY "R-RESUME D=" LK-D " TAG=" LS-TAG
           CALL "L1ACTC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ACTC.
       PROCEDURE DIVISION.
       Q.
           DISPLAY "C-SEES=" LS-TAG
           GOBACK.
       END PROGRAM L1ACTC.
       END PROGRAM L1ACTR.
       END PROGRAM L1CALLACT.
*>--- test
*> id: pb1133_recursive_container_static_ws
*> rules: [GR-11.10.4-5, GR-13.5.4-1, GR-14.6.2.3.2-3, GR-14.6.2.3.2-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1133 - A RECURSIVE PROGRAM THAT CONTAINS PROGRAMS OWNS STATIC WORKING-STORAGE, AND ITS CONTAINEES
      *>   REACH ITS GLOBAL DATA THROUGH THAT STATIC COPY.
      *>   13.5.4 GR1: the working-storage of a program that does not have the initial attribute is STATIC data (one
      *>     copy in the run unit); 14.6.2.3.3: static data is in the LAST-USED state when the program is activated
      *>     again; 14.6.2.3.2 case 3: it is placed in the INITIAL state "after the execution of a CANCEL statement
      *>     referencing the program"; 11.10.4 GR4: the RECURSIVE clause makes the program AND ANY PROGRAMS CONTAINED
      *>     WITHIN IT recursive, so INNER's working-storage is static too; 13.18.27.4 GR2: a contained program may
      *>     reference a global name of its container without describing it again.
      *>   Derived trace (every row computed from those rules, not from a run):
      *>     call 1: CTR 1, GCTR 11, GTAB(2) is 0, GBASE is AB; INNER: ICTR 1, GCTR 16, GTAB(2) 7, GBASE XY.
      *>     call 2 (last-used): CTR 2, GCTR 17, GTAB(2) still 7, GBASE still XY; INNER: ICTR 2, GCTR 22.
      *>     CANCEL "CONT1133" (case 3, and by 14.9.5 GR4 over the program it contains): everything back to initial.
      *>     call 3: CTR 1, GCTR 11, GTAB(2) 0 and GBASE AB again, INNER's ICTR 1 again.
      *>   Each leg can fail: the program is refused outright, or INNER's GCTR / GTAB / GBASE write lands in a private
      *>   copy (C pre-INNER shows the container's own value), or CANCEL leaves a static member behind.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1133OK.
       PROCEDURE DIVISION.
           CALL "CONT1133"
           CALL "CONT1133"
           CANCEL "CONT1133"
           CALL "CONT1133"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT1133 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTR PIC 99 VALUE 0.
       01 GCTR PIC 99 VALUE 10 GLOBAL.
       01 GTAB GLOBAL.
          05 TE PIC 9 OCCURS 3 INDEXED BY TI VALUE 0.
       01 GBASE PIC XX VALUE "AB" GLOBAL.
       01 GB REDEFINES GBASE PIC XX.
       PROCEDURE DIVISION.
           ADD 1 TO CTR
           ADD 1 TO GCTR
           DISPLAY "C CTR=" CTR " G=" GCTR " PRE=" TE (2) " " GB
           CALL "INNER1133"
           DISPLAY "C POST G=" GCTR " TE=" TE (2) " " GB
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1133.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ICTR PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO ICTR
           ADD 5 TO GCTR
           SET TI TO 2
           MOVE 7 TO TE (TI)
           MOVE "XY" TO GBASE
           DISPLAY "I ICTR=" ICTR " G=" GCTR
           GOBACK.
       END PROGRAM INNER1133.
       END PROGRAM CONT1133.
       END PROGRAM PB1133OK.
*>--- test
*> id: pb303_as_literal_figurative
*> rules: [SR-11.10.3-1]
*> portable: unverified
*>---
       *> kb/Work PB303 - ISO 11.10.3 syntax rule 1: "Literal-1 shall be an alphanumeric
       *> literal or a national literal and shall be neither a figurative constant nor a
       *> zero-length literal."  SPACE is a figurative constant (ISO 8.3.3.6), so the AS
       *> phrase may not carry it.  COBOL1794 is the ONE screen every AS site shares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303FIG AS SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
*>--- test
*> id: pb303_as_literal_zero_length
*> rules: [SR-11.10.3-1]
*> portable: unverified
*>---
       *> kb/Work PB303 - the zero-length half of ISO 11.10.3 syntax rule 1 ("shall be
       *> neither a figurative constant NOR A ZERO-LENGTH LITERAL").  It is pinned apart
       *> from the figurative-constant half because 11.3.3 SR1 (CLASS-ID) omits exactly
       *> this exclusion while keeping the other - verified on the printed page - so the
       *> two halves are independently observable and the asymmetry is deliberate, not a
       *> transcription slip.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303ZRO AS "".
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
*>--- test
*> id: pb303_as_in_contained_program
*> rules: [SR-11.10.3-2]
*> portable: unverified
*>---
       *> kb/Work PB303 - ISO 11.10.3 syntax rule 2 (PROGRAM-ID, FORMAT 1): "Literal-1
       *> shall not be specified in a program that is contained within another program."
       *> ISO 8.3.2.2 2) externalizes "program-names of outermost programs" only, and
       *> 8.4.6.3 scopes a contained program-name to its container, so a contained program
       *> has no externalized name for the phrase to give.  COBOL1795.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303OUT.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303INN AS "PB303INX".
       PROCEDURE DIVISION.
       INNER-P.
           GOBACK.
       END PROGRAM PB303INN.
       END PROGRAM PB303OUT.
*>--- test
*> id: pb1507-initial-in-recursive-program
*> rules: [SR-11.10.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 11.10.3 SR5: "The INITIAL clause shall not be specified if any program that directly or
      *>   indirectly contains this program is a recursive program." S5I1507 is INITIAL and is contained in the
      *>   RECURSIVE S5O1507. COBOL2755. The positive twin is conformance/2002/pb1507_source_unit_shapes_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5O1507 IS RECURSIVE.
       PROCEDURE DIVISION.
           DISPLAY "OUT"
           CALL "S5I1507"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5I1507 IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM S5I1507.
       END PROGRAM S5O1507.
*>--- test
*> id: pb1507-initial-indirectly-in-recursive-program
*> rules: [SR-11.10.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 11.10.3 SR5 says "directly or indirectly contains": S5C1507 is INITIAL and is contained in
      *>   the plain S5B1507, which is contained in the RECURSIVE S5A1507 - and S5B1507 IS a recursive program
      *>   (11.10.4 GR4: the RECURSIVE clause makes the programs contained within the program recursive). COBOL2755.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5A1507 IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "S5B1507"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5B1507.
       PROCEDURE DIVISION.
           CALL "S5C1507"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5C1507 IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM S5C1507.
       END PROGRAM S5B1507.
       END PROGRAM S5A1507.
*>--- test
*> id: pb1507_source_unit_shapes_legal
*> rules: [SR-11.10.3-5, FMT-10.6.1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1507 - THE LEGAL SPELLINGS NEXT TO THE 10.6.1 SHAPE RULES (negatives pb1507-*).
      *>   10.6.1: a function-definition is `FUNCTION-ID. ... [ procedure-division ] END FUNCTION name.` - the end marker
      *>     unbracketed, no contained slot - and it is a source unit of the compilation group, ahead of the program that
      *>     uses it; a program-definition is `[ procedure-division [ program-definition ] ... ] [ END PROGRAM name. ]`,
      *>     so MID1507 (a procedure division) contains LEAF1507, which is contained in a program that is itself
      *>     contained.
      *>   11.10.2 Format 1 + 5.2.6.4: the attribute group `IS { COMMON | { INITIAL | RECURSIVE } } PROGRAM` takes any
      *>     order, each alternative once: LEAF1507 is `IS INITIAL COMMON PROGRAM` - COMMON is allowed because it is
      *>     contained (11.10.3 SR4), INITIAL because no container is recursive (SR5).
      *>   Derived output: F=7 (the function); MID's working-storage is last-used (MID 1, MID 2) while the INITIAL
      *>     LEAF1507 starts from its VALUE on every activation (LEAF 1 twice).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F1507.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION F1507.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1507OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F1507.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION F1507
           DISPLAY "F=" X
           CALL "MID1507"
           CALL "MID1507"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID1507.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO M
           DISPLAY "MID " M
           CALL "LEAF1507"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAF1507 IS INITIAL COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO L
           DISPLAY "LEAF " L
           GOBACK.
       END PROGRAM LEAF1507.
       END PROGRAM MID1507.
       END PROGRAM PB1507OK.
*>--- test
*> id: pb1507-recursive-in-initial-program
*> rules: [SR-11.10.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1507 - 11.10.3 SR6: "The RECURSIVE clause shall not be specified if any program that directly or
      *>   indirectly contains this program is an initial program." S6I1507 is RECURSIVE and is contained in the
      *>   INITIAL S6O1507. COBOL2755.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6O1507 IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "OUT"
           CALL "S6I1507"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6I1507 IS RECURSIVE.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM S6I1507.
       END PROGRAM S6O1507.
*>--- test
*> id: pb154_cancel_cascade
*> rules: [SR-11.10.3-6, GR-13.5.4-2, GR-14.6.2.3.2-3, GR-14.9.5.4-4, GR-14.9.5.4-7]
*> accept: [2002, 2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB154CC.
      *> kb/Work PB154 - the CANCEL cascade on true GR7 premises. 14.9.18
      *> GR2's implicit CANCEL at an INITIAL program's return cascades
      *> (14.9.5 GR4) over its containee, so the second CALL "OUTER154"
      *> repeats W/A exactly (11.10.4 GR3 + 14.6.2.3.2). kb/Work PB1507:
      *> the containee is NOT RECURSIVE - an INITIAL program shall not
      *> contain a RECURSIVE one (11.10.3 SR6: "The RECURSIVE clause
      *> shall not be specified if any program that directly or
      *> indirectly contains this program is an initial program"), and
      *> the earlier text of this golden was nonconforming source. An
      *> explicit CANCEL of a container cascades over a
      *> NEVER-CALLED containee that owns a never-registered file
      *> connector: GR7 is "no action", not a close of nothing (the
      *> sibling shape NIST IC203A CNCL-TEST-04 measured). A repeated
      *> CANCEL is GR7's already-canceled no-op, and the re-CALL finds
      *> the initial state (GR3): C back to 0001. The recursive
      *> containee shapes are pb1133_recursive_container_static_ws.
       PROCEDURE DIVISION.
       MAIN.
           CALL "OUTER154"
           CALL "OUTER154"
           CALL "CONT154"
           CALL "CONT154"
           CANCEL "CONT154"
           CANCEL "CONT154"
           CALL "CONT154"
           GOBACK.
       END PROGRAM PB154CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER154 INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO W
           DISPLAY "W=" W
           CALL "INNERA154"
           CALL "INNERA154"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERA154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO A
           DISPLAY "A=" A
           GOBACK.
       END PROGRAM INNERA154.
       END PROGRAM OUTER154.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT154.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO C
           DISPLAY "C=" C
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEVER154.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "pb154cc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD NF.
       01 NF-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT NF
           CLOSE NF
           GOBACK.
       END PROGRAM NEVER154.
       END PROGRAM CONT154.
