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
           GOBACK.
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
           GOBACK.
END PROGRAM ECPTRNULL.
*>--- test
*> id: pb133_arg_mismatch_checked
*> rules: [GR-14.9.4.4-3]
*> accept: [2023]
*> portable: unverified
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
           GOBACK.
       END PROGRAM AM1S.
