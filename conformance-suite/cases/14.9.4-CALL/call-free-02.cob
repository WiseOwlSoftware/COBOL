*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb133_omitted_lenient
*> rules: [GR-14.9.4.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 wave C - ISO 14.9.4.4 GR12 with checking NOT enabled (14.6.13.1.1: "if checking
      *> for an exception that occurs is not enabled, no exception condition is raised"): the content of an
      *> omitted formal is undefined, and WiseOwl COBOL's DOCUMENTED implementor choice (the CA10 lenient
      *> posture) is the type's benign empty value - a numeric view answers zero. With
      *> >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON the same reference is the fatal EC in the CALLEE's own
      *> engine (never the caller's ON EXCEPTION phrase - GR3i).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           DISPLAY "B-LENIENT=" L-B
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
*>--- test
*> id: pb165_gr12_forward
*> rules: [GR-14.9.4.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB165 - ISO 8.8.4.8.4 GR1c with 14.9.4.4 GR12: forwarding an OMITTED formal parameter as an
      *> argument. GR12 - "If a parameter for which the omitted-argument condition is true is referenced in a
      *> called program, EXCEPT AS AN ARGUMENT or in the omitted-argument condition, the EC-PROGRAM-ARG-OMITTED
      *> exception condition is set to exist" - so this reference form neither raises nor reads. GR1c -
      *> "the result of the OMITTED test is true ... if the argument corresponding to data-name-1 is itself a
      *> formal parameter for which the omitted-argument condition is true" - so the omission is TRANSITIVE,
      *> through any number of forwardings, and independently of the passing mode written on the forward.
      *> Two shapes, both measured WRONG before PB165 (each printed INNER-SEES-PRESENT):
      *>   C  the forward is BY CONTENT - the snapshot read the omitted formal's accessor;
      *>   G  the formal is a GROUP, i.e. NOT carrier-resident - the copy-in field was forwarded, and a fresh
      *>      carrier over a field always answers IsNull false.
      *> The already-landed shape (an elementary formal forwarded BY REFERENCE) is pb133_omitted_transitive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165F.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB165FC" AS NESTED USING OMITTED
           CALL "PB165FG" AS NESTED USING OMITTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165FC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL LC.
       M1.
           CALL "PB165FC2" AS NESTED USING BY CONTENT LC
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165FC2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC2 PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL LC2.
       M2.
           IF LC2 IS OMITTED
             DISPLAY "C-TRANSITIVE-OMITTED"
           ELSE
             DISPLAY "C-PRESENT"
           END-IF
           GOBACK.
       END PROGRAM PB165FC2.
       END PROGRAM PB165FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165FG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG-A PIC X(3).
          05 LG-B PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL LG.
       M3.
           CALL "PB165FG2" AS NESTED USING LG
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165FG2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LH.
          05 LH-A PIC X(3).
          05 LH-B PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL LH.
       M4.
           IF LH IS OMITTED
             DISPLAY "G-TRANSITIVE-OMITTED"
           ELSE
             DISPLAY "G-PRESENT"
           END-IF
           GOBACK.
       END PROGRAM PB165FG2.
       END PROGRAM PB165FG.
       END PROGRAM PB165F.
*>--- test
*> id: pb971-arg-omitted-below-2002
*> rules: [GR-14.9.4.4-12]
*> portable: unverified
*>---
      *> kb/Work PB971 -- the *-ARG-OMITTED conditions (ISO 14.9.4.4 GR12, 8.4.3.2.4 GR8, 14.9.23.4 GR10)
      *> need an omittable formal, and the OPTIONAL phrase of the procedure division header and the OMITTED
      *> argument are COBOL-2002 introductions: at COBOL-85 the program draws the omitted-arguments
      *> edition diagnostic rather than binding a reference that could raise the condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P971NS.
       PROCEDURE DIVISION.
           CALL "P971NS" AS P971NS USING OMITTED
           STOP RUN.
       END PROGRAM P971NG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971NS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X.
           DISPLAY "X=[" X "]"
           EXIT PROGRAM.
       END PROGRAM P971NS.
*>--- test
*> id: pb971_program_arg_omitted
*> rules: [GR-14.9.4.4-12]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB971 - ISO 14.9.4.4 GR12: "If a parameter for which the
      *> omitted-argument condition is true is referenced in a called program,
      *> except as an argument or in the omitted-argument condition, the
      *> EC-PROGRAM-ARG-OMITTED exception condition is set to exist." Table 13:
      *> Fatal. With checking ON, EVERY reference raises it - an elementary
      *> formal (X), a subordinate of a group formal (G1, G2), a redefinition of
      *> a formal (R9), and a GLOBAL formal referenced from a contained program
      *> (P971N) - and the called program's own declarative (14.6.13.1.3 item 5)
      *> reports it; RESUME AT NEXT STATEMENT abandons the interrupted statement
      *> (so its DISPLAY/MOVE has no effect). The two exemptions raise nothing:
      *> the IS OMITTED condition, and X/G passed as ARGUMENTS to P971F, where
      *> the omission is transitive (8.8.4.8.4 GR1c). The second CALL supplies
      *> every argument: no reference raises, so N stays 00. The OMITTED call is the
      *> program-prototype Format 2 (14.9.4.2 prints OMITTED there only), so P971C is
      *> a REPOSITORY program-specifier (kb/Work PB3996). Its definition follows the
      *> paragraph, so it is not "specified previously" (12.3.8.3 SR14): the program
      *> prototype definition ahead of every unit (10.6.2 SR1) supplies GR10 b)'s
      *> details (kb/Work PB2103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X OPTIONAL G OPTIONAL R.
       END PROGRAM P971C.
      >>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P971C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(4) VALUE "ABCD".
       01 WG.
          05 WG1 PIC X(2) VALUE "GH".
          05 WG2 PIC 9(2) VALUE 42.
       01 WR PIC X(4) VALUE "0123".
       PROCEDURE DIVISION.
           CALL "P971C" AS P971C USING OMITTED OMITTED OMITTED
           DISPLAY "M-SECOND"
           CALL "P971C" USING WA WG WR
           DISPLAY "M-END WG1=" WG1
           STOP RUN.
       END PROGRAM P971M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 N PIC 9(2).
       LINKAGE SECTION.
       01 X PIC X(4).
       01 G GLOBAL.
          05 G1 PIC X(2).
          05 G2 PIC 9(2).
       01 R PIC X(4).
       01 R9 REDEFINES R PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL X OPTIONAL G OPTIONAL R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       H-P.
           ADD 1 TO N
           DISPLAY "  C-CAUGHT " N "=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE 0 TO N
           IF X IS OMITTED DISPLAY "X-OMITTED" END-IF
           CALL "P971F" USING X G
           DISPLAY "X=[" X "]"
           MOVE X TO W
           MOVE "ZZ" TO G1
           DISPLAY "G2=" G2
           DISPLAY "R9=" R9
           CALL "P971N"
           DISPLAY "N=" N
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HN SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
       HN-P.
           ADD 1 TO K
           DISPLAY "  N-CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       N-P.
           DISPLAY "NESTED G1=[" G1 "]"
           DISPLAY "NESTED K=" K
           GOBACK.
       END PROGRAM P971N.
       END PROGRAM P971C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P971F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 FX PIC X(4).
       01 FG PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL FX OPTIONAL FG.
           IF FX IS OMITTED
               DISPLAY "F-X-OMITTED"
           ELSE
               DISPLAY "F-X=" FX
           END-IF
           IF FG IS OMITTED DISPLAY "F-G-OMITTED" END-IF
           GOBACK.
       END PROGRAM P971F.
*>--- test
*> id: ec_program_ptr_null
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.4.4 GR3b names TWO DISTINCT conditions for a CALL that cannot proceed: "If the data item
      *> referenced by identifier-1 contains the predefined address NULL, the EC-PROGRAM-PTR-NULL exception
      *> condition is set to exist. If the program cannot be located or identifier-1 references a zero-length
      *> item, the EC-PROGRAM-NOT-FOUND exception condition is set to exist." A NULL program-pointer is the
      *> FIRST of them. (GR3g's "invalid program address … undefined" governs a NON-null bad address.)
      *> Table 13: EC-PROGRAM-PTR-NULL is Fatal, so RESUME AT NEXT STATEMENT (§2023:14.9.33) is what keeps the run
      *> unit alive past the failed CALL — without it §2023:14.6.13.1.3 #5 terminates abnormally after the
      *> declarative. That no-RESUME arm is covered by
      *> ExceptionConditionConformanceTests.CallPointerNull_Enabled_NoHandler_FatalTerminates.
      *>
      *> Two defects had to be fixed together for this to work, and either alone leaves it broken: the runtime
      *> raised EC-PROGRAM-NOT-FOUND for the NULL case (so this declarative could never select), and
      *> EC-PROGRAM-PTR-NULL was absent from the binder's EC-PROGRAM family list (so the CALL was emitted with
      *> no guard at all to catch it).
      >>TURN EC-PROGRAM-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECPTRNULL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPTR USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-PTR-NULL.
       H-P.
           DISPLAY "HANDLED-PTR-NULL".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET PPTR TO NULL.
           CALL PPTR.
           DISPLAY "AFTER".
           STOP RUN.
*>--- test
*> id: pb133_arg_mismatch_checked
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB133 wave C2b - ISO 14.8.2.1 via 14.9.4.4 GR3d: a dynamic Format-1 CALL supplying one
      *> argument against two REQUIRED formals raises EC-PROGRAM-ARG-MISMATCH at activation - but ONLY
      *> "if checking for it is enabled in both the activated program and activating runtime element"
      *> (the >>TURN covers both units' PD entries and the site). GR3h routes it to the ON EXCEPTION
      *> phrase. Derived: MISMATCH-CAUGHT.
      >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "AM1S" USING W-A ON EXCEPTION DISPLAY "MISMATCH-CAUGHT"
           END-CALL
           STOP RUN.
       END PROGRAM AM1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       P.
           GOBACK.
       END PROGRAM AM1S.
*>--- test
*> id: pb133_arg_mismatch_lenient
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 wave C2b - the GR3d gate's LENIENT half: with checking NOT enabled (14.6.13.1.1),
      *> the same one-argument call to a two-formal program PROCEEDS - the missing trailing argument
      *> behaves as OMITTED (the documented posture; the design doc's "a missing parameter behaves as
      *> omitted"), so the callee runs and its reference to L-B reads the benign lenient zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "AM1S" USING W-A
           GOBACK.
       END PROGRAM AM1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AM1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       P.
           DISPLAY "S-RAN B=" L-B
           GOBACK.
       END PROGRAM AM1S.
*>--- test
*> id: pb5762-call-by-reference-subscript-bound-2023
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB5762 - EC-BOUND-SUBSCRIPT AT A TABLE ELEMENT PASSED BY REFERENCE.
      *> §2023:14.9.4.4 GR3: "If an exception condition exists, no program is called and execution proceeds as specified in
      *> general rule 3g" (cite.py --check validated), and §2023:8.4.2.3.4 GR2 (--check validated) makes a subscript greater than the
      *> highest permissible occurrence number the EC-BOUND-SUBSCRIPT condition. A table whose element is an argument
      *> BY REFERENCE with a variable subscript is held in cell storage, and a reference to any element of it locates the
      *> element by a window, not by the table accessor; the subscript's range test is owed there as at every other
      *> reference. >>TURN is COBOL-2002 (§2023:7.3.25); the refusal at 85 is pinned by pb5762-call-by-reference-subscript-below-2002.
      *>
      *> WHY EACH LEG CAN FAIL (before PB5762 the window carried no range test, so legs 1 and 2 raised nothing):
      *>   1  IX = 4 (> 3): MOVE T(IX) TO A4        -> DECL-BOUND, then "M1 END"
      *>   2  IX = 4: CALL ... USING T(IX)         -> DECL-BOUND, the callee is NOT called, then "M2 END"
      *>   3  IX = 2 (in range): the same CALL     -> the callee runs on T(2) = "BBBB", then "M3 END"
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 IX PIC 9 VALUE 4.
       01 A4 PIC X(4) VALUE "ARG4".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-BOUND-P.
           DISPLAY "DECL-BOUND [" FUNCTION EXCEPTION-STATUS "]"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE "BBBB" TO T(2)
           MOVE T(IX) TO A4
           DISPLAY "M1 END"
           CALL "PB5762BS" USING T(IX)
           DISPLAY "M2 END"
           MOVE 2 TO IX
           CALL "PB5762BS" USING T(IX)
           DISPLAY "M3 END"
           STOP RUN.
       END PROGRAM PB5762B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5762BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 PIC X(4).
       PROCEDURE DIVISION USING L4.
           DISPLAY "S RAN [" L4 "]"
           GOBACK.
       END PROGRAM PB5762BS.
*>--- test
*> id: pb606-call-not-on-propagated-below-2002
*> rules: [GR-14.9.4.4-3]
*> portable: unverified
*>---
      *> The REJECT half of conformance:cases/14.9.4-CALL/pb606_call_not_on_propagated
      *> (kb/Work PB606). ISO 14.9.4.4 GR3 i)'s "if an exception condition
      *> is propagated from the called program" needs the GOBACK RAISING
      *> phrase (14.9.18) and USE AFTER EXCEPTION CONDITION - ISO/IEC
      *> 1989:2002 introductions. At COBOL-85 this source does not describe
      *> a program, so the compiler refuses the first construct the edition
      *> does not have with COBOL0900 rather than running NOT ON
      *> EXCEPTION over a dropped condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N85.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB606N85S"
               NOT ON EXCEPTION DISPLAY "NOT-ON"
           END-CALL.
           STOP RUN.
       END PROGRAM PB606N85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N85S.
       PROCEDURE DIVISION RAISING EC-USER-PB6N.
       S-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6N.
       END PROGRAM PB606N85S.
*>--- test
*> id: pb606_call_not_on_propagated
*> rules: [GR-14.9.4.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB606 - ISO 14.9.4.4 GR3 i): "If an exception condition
      *> is propagated from the called program, execution continues as
      *> specified in 14.6.13.1, Exception conditions; otherwise, control
      *> is transferred to the end of the CALL statement or, if the NOT ON
      *> EXCEPTION phrase is specified, to imperative-statement-2". The
      *> two outcomes are ALTERNATIVES: a propagated condition never also
      *> runs NOT ON EXCEPTION, and 14.6.13.1.4 3) says the same for a
      *> nonfatal condition whose declarative completes normally.
      *> 14.9.18.4 GR1 b) raises the propagated condition in the activator
      *> only if checking for it is enabled THERE, so EC-USER-PB6B (never
      *> turned on) propagates nothing and NOT ON EXCEPTION runs.
      *>
      *> C1 EC-USER-PB6A, declarative RESUMEs AT NEXT STATEMENT -> DECL-A
      *> C2 EC-USER-PB6C, declarative completes normally      -> DECL-C
      *> C3 EC-USER-PB6B, checking not enabled -> NOT ON runs  -> NOT-ON-3
      *> C4 a plain GOBACK, nothing propagated -> NOT ON runs  -> NOT-ON-4
      *> C5 ON and NOT ON both written, C1's callee -> neither phrase runs
      >>TURN EC-USER-PB6A CHECKING ON
      >>TURN EC-USER-PB6C CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB6A.
       DA-P.
           DISPLAY "DECL-A".
           RESUME AT NEXT STATEMENT.
       DC SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PB6C.
       DC-P.
           DISPLAY "DECL-C".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB606A"
               NOT ON EXCEPTION DISPLAY "NOT-ON-1"
           END-CALL.
           DISPLAY "AFTER-1".
           CALL "PB606C"
               NOT ON EXCEPTION DISPLAY "NOT-ON-2"
           END-CALL.
           DISPLAY "AFTER-2".
           CALL "PB606B"
               NOT ON EXCEPTION DISPLAY "NOT-ON-3"
           END-CALL.
           DISPLAY "AFTER-3".
           CALL "PB606N"
               NOT ON EXCEPTION DISPLAY "NOT-ON-4"
           END-CALL.
           DISPLAY "AFTER-4".
           CALL "PB606A"
               ON EXCEPTION DISPLAY "ON-5"
               NOT ON EXCEPTION DISPLAY "NOT-ON-5"
           END-CALL.
           DISPLAY "AFTER-5".
           STOP RUN.
       END PROGRAM PB606M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606A.
       PROCEDURE DIVISION RAISING EC-USER-PB6A.
       A-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6A.
       END PROGRAM PB606A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606B.
       PROCEDURE DIVISION RAISING EC-USER-PB6B.
       B-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6B.
       END PROGRAM PB606B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606C.
       PROCEDURE DIVISION RAISING EC-USER-PB6C.
       C-P.
           GOBACK RAISING EXCEPTION EC-USER-PB6C.
       END PROGRAM PB606C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB606N.
       PROCEDURE DIVISION.
       N-P.
           GOBACK.
       END PROGRAM PB606N.
*>--- test
*> id: pb165_dynamic_length_boundary
*> rules: [GR-14.9.4.4-3, GR-14.9.4.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB165 - a DYNAMIC LENGTH formal parameter across the activation boundary, the THIRD length
      *> regime (13.18.19: "the length of the data item defined by the entry can vary. The minimum length of
      *> the data item is zero"; 13.18.19.3 SR1 pins its PICTURE at exactly ONE 'X' or 'N' symbol).
      *>   REF  14.2.3 GR8 - "the activated runtime element operates as if the formal parameter occupies the
      *>        same storage area as the argument": the callee sees the argument's CURRENT 7 characters, and
      *>        its own MOVE of a 2-character value leaves the caller's item at length 2 (no padding -
      *>        8.5.1.10.4 / 13.18.19.4 GR1).
      *>   CON  14.2.3 GR9's SECOND regime - for a NESTED call the allocated record is "a dynamic-length
      *>        elementary item of the same category and described with the same dynamic-length-structure-name
      *>        as the formal parameter", with the argument as the sending operand of a MOVE: the 7-character
      *>        argument arrives whole, and the callee's store does NOT reach the caller.
      *> Measured before PB165: BOTH printed length 1 and a single character, because the formal-carrier width
      *> dispatch had an ANY LENGTH arm and a fixed arm and no DYNAMIC LENGTH arm - so it took the fixed arm at
      *> the item's PICTURE length, which SR1 guarantees is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDEFG" TO D
           CALL "PB165DR" AS NESTED USING D
           DISPLAY "REF-AFTER=[" D "] LEN=" FUNCTION LENGTH(D)
           MOVE "ABCDEFG" TO D
           CALL "PB165DC" AS NESTED USING BY CONTENT D
           DISPLAY "CON-AFTER=[" D "] LEN=" FUNCTION LENGTH(D)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165DR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LD.
       M1.
           DISPLAY "REF-IN=[" LD "] LEN=" FUNCTION LENGTH(LD)
           MOVE "ZY" TO LD
           GOBACK.
       END PROGRAM PB165DR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165DC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING LE.
       M2.
           DISPLAY "CON-IN=[" LE "] LEN=" FUNCTION LENGTH(LE)
           MOVE "QP" TO LE
           GOBACK.
       END PROGRAM PB165DC.
       END PROGRAM PB165D.
*>--- test
*> id: pb165_returning_wide_carrier
*> rules: [GR-14.9.4.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB165 closing GR-14.9.4.4-4 - ISO 14.9.4.4 GR4: "If a RETURNING phrase is specified, the
      *> result of the activated program is placed into identifier-3." The delivery has to be TOTAL over the
      *> carriers this compiler emits. Measured before PB165: the character-shaped delivery leg stored only
      *> into a string carrier or, via long.TryParse, a long one - so a result reaching a PIC 9(30)
      *> identifier-3 (an Int128/UInt128 carrier, i.e. EVERY receiver past 18 digits) was DISCARDED with no
      *> store and no diagnostic; R kept its previous value 7. Here the pair is a DYNAMIC (Format 1) CALL,
      *> where no bind-time 14.8.3 screen exists, and the callee's returning item is category alphanumeric
      *> while identifier-3 is category numeric - a pair 14.8.3.3 declares non-conforming, which 14.9.4.4 GR3d
      *> makes EC-PROGRAM-ARG-MISMATCH when checking is enabled in both elements. It is NOT enabled here, so
      *> the call proceeds; what GR4 forbids is the result not arriving at all. The digit image "000123" is
      *> what the receiver would have seen had the pair conformed by length, and that is what it receives.
      *> W pins the same GR4 sentence on the CONFORMING wide pair, so the golden fails if the total delivery
      *> were "fixed" by breaking the identical-description case. P pins GR4 over a USAGE POINTER returning
      *> item - the carrier whose missing StoreReturn leg was a raw Roslyn CS1503 on conforming source before
      *> kb/Work PB133 wave B, and which the totality rule now keeps loud rather than lost if it regresses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(30) VALUE 7.
       01 W PIC 9(30) VALUE 0.
       01 P USAGE POINTER.
       01 T PIC X(4) VALUE "TGT".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB165RC" RETURNING R
           DISPLAY "R=" R
           CALL "PB165RW" RETURNING W
           DISPLAY "W=" W
           SET P TO ADDRESS OF T
           CALL "PB165RP" RETURNING P
           IF P = NULL
             DISPLAY "P=NULL"
           ELSE
             DISPLAY "P=NOT-NULL"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(6).
       PROCEDURE DIVISION RETURNING LR.
       M1.
           MOVE "000123" TO LR
           GOBACK.
       END PROGRAM PB165RC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW PIC 9(30).
       PROCEDURE DIVISION RETURNING LW.
       M2.
           MOVE 123456789012345678901234567890 TO LW
           GOBACK.
       END PROGRAM PB165RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165RP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION RETURNING LP.
       M3.
           SET LP TO NULL
           GOBACK.
       END PROGRAM PB165RP.
       END PROGRAM PB165R.
