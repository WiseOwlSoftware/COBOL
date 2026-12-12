*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1365-turn-off-with-location
*> rules: [FMT-7.3.25.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.25.2 general format, printed diagram (PDF page 115, rendered): CHECKING { ON [ WITH LOCATION ] | OFF } with
*> OFF has no WITH LOCATION alternative: { ON [ WITH LOCATION ] | OFF }. kb/Work PB1365. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365N02.
       PROCEDURE DIVISION.
       >>TURN EC-SIZE CHECKING OFF WITH LOCATION
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1382_successful_read_raises_io_warning_for_the_use_declarative
*> rules: [GR-7.3.25.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1382 - ISO 9.1.13.1: a successful completion with an I-O status other than 00 is
      *>   EC-I-O-WARNING; with it turned on explicitly (7.3.25.4 GR4) a USE declarative for it
      *>   runs after a SUCCESSFUL sequential READ (status 06: the 20-character line is longer
      *>   than the 5-character record), and 14.6.13.1.4 3) then does NOT execute the NOT AT END
      *>   imperative. The READ emitter used to call the hook only on its failure branch.
      *>   cite.py: OK 14.6.13.1.4 3), OK 9.1.13.1
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1382P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1382.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1382.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(20).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       H-P.
           DISPLAY "DECL " FS " " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJKLMNOPQRST" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F2
           READ F2
               AT END DISPLAY "END"
               NOT AT END DISPLAY "NOTEND " FS
           END-READ
           DISPLAY "AFTER " FS
           CLOSE F2
           GOBACK.
END PROGRAM PB1382P.
*>--- test
*> id: pb1365_turn_checking_implied_on
*> rules: [GR-7.3.25.4-6, FMT-7.3.25.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.25.2 general format, printed diagram (PDF page 115, rendered): CHECKING { ON [ WITH LOCATION ] | OFF } with
      *> ONLY OFF and LOCATION underlined - ON and WITH are optional words (5.2.3), so the ON alternative may be omitted; 7.3.25.4 GR6:
      *> "If the ON phrase is specified or implied, checking ... is enabled" (cite.py --check 7.3.25.4 "If the ON phrase is specified or
      *> implied" -> OK 6)). kb/Work PB1365. Fixed form.
      *> With checking ON the out-of-range subscript (5 of 3) sets EC-BOUND-SUBSCRIPT (8.4.2.3.4 GR2, Table 13: fatal) and the
      *> declarative runs; with checking off nothing is named. The expected output is therefore the handler line, then AFTER.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365OK1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM PB1365OK1.
*>--- test
*> id: pb1365_turn_checking_location_optional_with
*> rules: [GR-7.3.25.4-6, FMT-7.3.25.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.25.2 general format, printed diagram (PDF page 115, rendered): CHECKING { ON [ WITH LOCATION ] | OFF } with
      *> ONLY OFF and LOCATION underlined - ON and WITH are optional words (5.2.3), so the ON alternative may be omitted; 7.3.25.4 GR6:
      *> "If the ON phrase is specified or implied, checking ... is enabled" (cite.py --check 7.3.25.4 "If the ON phrase is specified or
      *> implied" -> OK 6)). kb/Work PB1365. Fixed form.
      *> With checking ON the out-of-range subscript (5 of 3) sets EC-BOUND-SUBSCRIPT (8.4.2.3.4 GR2, Table 13: fatal) and the
      *> declarative runs; with checking off nothing is named. The expected output is therefore the handler line, then AFTER.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365OK3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM PB1365OK3.
*>--- test
*> id: pb1365_turn_checking_with_location_implied_on
*> rules: [GR-7.3.25.4-6, FMT-7.3.25.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.25.2 general format, printed diagram (PDF page 115, rendered): CHECKING { ON [ WITH LOCATION ] | OFF } with
      *> ONLY OFF and LOCATION underlined - ON and WITH are optional words (5.2.3), so the ON alternative may be omitted; 7.3.25.4 GR6:
      *> "If the ON phrase is specified or implied, checking ... is enabled" (cite.py --check 7.3.25.4 "If the ON phrase is specified or
      *> implied" -> OK 6)). kb/Work PB1365. Fixed form.
      *> With checking ON the out-of-range subscript (5 of 3) sets EC-BOUND-SUBSCRIPT (8.4.2.3.4 GR2, Table 13: fatal) and the
      *> declarative runs; with checking off nothing is named. The expected output is therefore the handler line, then AFTER.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365OK2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM PB1365OK2.
*>--- test
*> id: pb1381_turn_at_procedure_header
*> rules: [GR-7.3.25.4-6, GR-7.3.25.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:7.3.25.4 GR6/GR8 - a >>TURN written between an activated
      *> element's DATA DIVISION and its PROCEDURE DIVISION header
      *> governs that header, so it decides the activated half of the
      *> "enabled in both" parameter-conformance gates (kb/Work PB1381)
      *> RULE §2023:7.3.25.4 GR6: "checking for the exception condition
      *>   associated with exception-name-1 is enabled for the procedure
      *>   division statements and procedure division headers that
      *>   follow in the compilation group".
      *>   cite.py --check 7.3.25.4 "procedure division statements and
      *>   procedure division headers that follow in the compilation
      *>   group" -> OK §2023:7.3.25.4 GR6
      *> RULE §2023:7.3.25.4 GR8: the OFF phrase disables checking "for all
      *>   procedure division statements and procedure division headers
      *>   that follow in the compilation group".
      *>   cite.py --check 7.3.25.4 "checking for the exception condition
      *>   associated with exception-name-1 is disabled for all
      *>   procedure division statements and procedure division
      *>   headers" -> OK §2023:7.3.25.4 GR8
      *> RULE §2023:14.9.4.4 GR3d: EC-PROGRAM-ARG-MISMATCH "is set to exist
      *>   if checking for it is enabled in both the activated program
      *>   and activating runtime element".
      *>   cite.py --check 14.9.4.4 "is set to exist if checking for it
      *>   is enabled in both the activated program and activating
      *>   runtime element" -> OK §2023:14.9.4.4 GR3
      *> RULE §2023:14.9.23.4 GR7c: the same "enabled in both the activated
      *>   method and the activating runtime element" gate for
      *>   EC-OO-UNIVERSAL (cite.py --check 14.9.23.4 "is set to exist if
      *>   checking for it is enabled in both the activated method and
      *>   the activating runtime element" -> OK §2023:14.9.23.4 GR7).
      *>   GR7 c) is reached only by a BOUND method: GR7 b) resolves
      *>   first by §2023:9.3.6, whose match rules require a BY REFERENCE
      *>   argument to have the formal's PICTURE (cite.py --check 9.3.6
      *>   "has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC
      *>   LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" -> OK,
      *>   labelled 3) d) 5. - the transcription nests e) under d)), so
      *>   a USING descriptor mismatch matches NO method and is §2023:9.3.6
      *>   6)'s EC-OO-METHOD ("otherwise, the EC-OO-METHOD exception
      *>   condition is set to exist" -> OK §2023:9.3.6 6)). A RETURNING
      *>   item only has to be a MOVE receiver (§2023:9.3.6 7) -> OK), so a
      *>   PIC 9(6) receiver BINDS a PIC 9(4) returning method, and
      *>   §2023:14.8.3.3's same-PICTURE conformance ("the receiving operand
      *>   shall have the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH,
      *>   JUSTIFIED, PICTURE, SIGN, and USAGE clauses" -> OK §2023:14.8.3.3)
      *>   is the violation GR7 c) names.
      *> §2023:14.8.4.1's "before the Environment division" fold point is
      *>   the EC-EXTERNAL conditions' alone; it is not these rules'.
      *> SET-UP: line 1 enables both conditions, so every activating
      *>   statement of PB1381P is enabled. The CALLs pass TWO
      *>   arguments to one-formal programs (a count violation); the
      *>   INVOKE receives TAKE's PIC 9(4) returning item into PIC 9(6)
      *>   through a universal object reference (bound by §2023:9.3.6 7),
      *>   a §2023:14.8.3.3 returning-item conformance violation).
      *>   PB1381A: EC-ALL OFF before its IDENTIFICATION DIVISION, then
      *>     EC-PROGRAM-ARG-MISMATCH ON just before its header.
      *>   PB1381B: EC-PROGRAM-ARG-MISMATCH OFF just before its header.
      *>   Method TAKE: EC-OO-UNIVERSAL ON just before its header (the
      *>     state at its METHOD-ID line is OFF, from PB1381A's EC-ALL).
      *>   (A method whose header is DISABLED has no golden leg: with
      *>   the condition not enabled in both, a nonconforming universal
      *>   crossing stops the run unit as an implementor-defined fatal
      *>   error - OoEmitter.OoUnivStop.)
      *> EXPECTED OUTPUT, DERIVED:
      *>   A EXC [EC-PROGRAM-ARG-MISMATCH] (the name padded to the
      *>        31-character EXCEPTION-STATUS value): enabled at
      *>        PB1381A's header and at the CALL - set, and the call
      *>        is not successful.
      *>   IN-B / B OK: disabled at PB1381B's header - not set, the
      *>        call succeeds.
      *>   HANDLED=EC-OO-UNIVERSAL / C AFTER: enabled at TAKE's
      *>        header and at the INVOKE - set, the declarative runs
      *>        and RESUME AT NEXT STATEMENT continues.
      >>TURN EC-PROGRAM-ARG-MISMATCH EC-OO-UNIVERSAL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1381P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1381C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 PA PIC X(8) VALUE "PB1381A".
       01 PB PIC X(8) VALUE "PB1381B".
       01 O USAGE OBJECT REFERENCE.
       01 C USAGE OBJECT REFERENCE PB1381C.
       01 W PIC 9(6) VALUE 000007.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL PA USING A A
             ON EXCEPTION
               DISPLAY "A EXC [" FUNCTION EXCEPTION-STATUS
                   "]"
             NOT ON EXCEPTION DISPLAY "A OK"
           END-CALL
           CALL PB USING A A
             ON EXCEPTION
               DISPLAY "B EXC [" FUNCTION EXCEPTION-STATUS
                   "]"
             NOT ON EXCEPTION DISPLAY "B OK"
           END-CALL
           INVOKE PB1381C "NEW" RETURNING C
           SET O TO C
           INVOKE O "TAKE" RETURNING W
           DISPLAY "C AFTER"
           GOBACK.
       END PROGRAM PB1381P.
       >>TURN EC-ALL CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1381A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       PROCEDURE DIVISION USING X.
       P-MAIN.
           DISPLAY "IN-A"
           GOBACK.
       END PROGRAM PB1381A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1381B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING OFF
       PROCEDURE DIVISION USING X.
       P-MAIN.
           DISPLAY "IN-B"
           GOBACK.
       END PROGRAM PB1381B.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1381C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9(4).
       >>TURN EC-OO-UNIVERSAL CHECKING ON
       PROCEDURE DIVISION RETURNING LK.
       MAIN-P.
           DISPLAY "IN-TAKE".
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB1381C.
*>--- test
*> id: pb963-turn-file-name-below-2002
*> rules: [GR-7.3.25.4-6, GR-7.3.25.4-8]
*> portable: unverified
*>---
      *> kb/Work PB963 - THE EDITION FLOOR OF >>TURN's file-name-1 ARM.
      *>   cite.py --check 7.3.25.4 "if file-name-1 is specified,
      *>     checking is enabled only for exception conditions
      *>     associated with that file-name" -> OK §2023:7.3.25.4 GR6
      *> The TURN directive (§2023:7.3.25) is a COBOL-2002 introduction, so at
      *> --std 85 the version-conformance pass rejects it (COBOL0900).
      *> Everything else below is legal COBOL-85: delete the directive
      *> line and it compiles at 85, which makes COBOL0900 here
      *> attributable to the directive and to nothing else. The positive
      *> half is 2002/pb963_turn_file_name_arms.
       >>TURN EC-I-O-AT-END F1 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB963N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB963N1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END
               DISPLAY "F1 AT END".
           CLOSE F1.
           STOP RUN.
*>--- test
*> id: exception_statement_ambient
*> rules: [GR-7.3.25.4-7, GR-14.6.13.1.3-4, GR-14.9.9.4-1, RV-15.30.3-1, RV-15.32.3-1, RV-15.32.3-2, DOC-A.1-139, DOC-A.1-204]
*> accept: [2023]
*> portable: unverified
*>---
>>TURN EC-RANGE-SEARCH-NO-MATCH CHECKING ON WITH LOCATION
>>TURN EC-SIZE-TRUNCATION CHECKING ON
      *> kb/Work R14 - the (statement, location) pair travels on the AMBIENT statement context, so raise
      *> sites that cannot thread it positionally (SEARCH's range conditions, CONTINUE AFTER) still answer
      *> ISO/IEC 1989:2023 15.32.3 r2 / 15.30.3 r2 under WITH LOCATION:
      *>   15.32.3 r2 - the returned value is the NAME OF THE STATEMENT that caused the condition, from
      *>                Table 12's 'Statement name' column (r3), 63 chars left-justified space-filled.
      *>   15.32.3 r1 - without LOCATION (and this implementation saves nothing then - CONFORMANCE.md),
      *>                63 spaces; the rule is PER-CONDITION, so the WITH LOCATION on the SEARCH condition
      *>                must not contaminate the EC-SIZE-TRUNCATION answer (the R06 rule, re-pinned here
      *>                across the R14 channel change).
      *>   14.9.28.4 GR14 - an exception-checking PERFORM implicitly enables its WHEN-named conditions
      *>                over imperative-statement-1 (WITH LOCATION iff the PERFORM says LOCATION) - and
      *>                imp-1 may START ON THE PERFORM'S OWN LINE, which previously escaped the enable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R14ECSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC 99 OCCURS 5 TIMES INDEXED BY IX.
       01 SMALL-X PIC 99.
       01 NEG PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH E WHEN E(IX) = 99 CONTINUE END-SEARCH.
           DISPLAY "S1=[" FUNCTION EXCEPTION-STATEMENT "]".
           DISPLAY "S2=[" FUNCTION EXCEPTION-LOCATION "]".
           COMPUTE SMALL-X = 12345 ON SIZE ERROR CONTINUE END-COMPUTE.
           DISPLAY "C1=[" FUNCTION EXCEPTION-STATEMENT "]".
           DISPLAY "C2=[" FUNCTION EXCEPTION-LOCATION "]".
           PERFORM WITH LOCATION CONTINUE AFTER NEG SECONDS WHEN EC-CONTINUE-LESS-THAN-ZERO CONTINUE END-PERFORM.
           DISPLAY "T1=[" FUNCTION EXCEPTION-STATEMENT "]".
           DISPLAY "T2=[" FUNCTION EXCEPTION-LOCATION "]".
           GOBACK.
END PROGRAM R14ECSTMT.
*>--- test
*> id: pb2740-omitted-branch-turn-name-below-2023
*> rules: [SR-7.3.25.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.2.1 (cite.py --check 7.2.1 "syntactically correct in the initial source text and library text" -> OK)
*> with 7.3.25.3 SR2 (cite.py --check 7.3.25.3 "Exception-name-1 shall be one of the exception names listed in 14.6.13.1" -> OK):
*> the EC-EXTERNAL family is listed by the 2023 edition's 14.6.13.1 and not by the 2002/2014 editions' (ExceptionCatalog
*> introducedIn 2023, VERSION_CHANGE_REFERENCE rows 40/61), so a TURN naming it is malformed at 2002/2014 inside an omitted
*> >>IF branch as in a compiled one (COBOL0878 - the code the compiled twin, ec-external-turn-below-2023, pins).
*> At --std 85 the TURN directive itself is refused first (COBOL0900). kb/Work PB2740.
       >>IF 1 = 0
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2740N02.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb2740-omitted-branch-turn-unknown-name
*> rules: [SR-7.3.25.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.2.1 (cite.py --check 7.2.1 "syntactically correct in the initial source text and library text" -> OK):
*> compiler directives shall be syntactically correct in the initial source text, and text-1 of an IF directive may be any kind
*> of source lines, compiler directives included (7.3.16.3 SR6, cite.py OK), so the omitted branch of >>IF 1 = 0 is such text.
*> 7.3.25.3 SR2 (cite.py --check 7.3.25.3 "Exception-name-1 shall be one of the exception names listed in 14.6.13.1" -> OK):
*> EC-NOSUCH is not one of them, so this TURN directive is malformed exactly as it is outside the >>IF (COBOL0711 - the
*> same code the compiled twin, pb1531-ec-imp-suffix-turn, pins). It compiled clean: the SR2 check lived in the binder,
*> which reads compiled events alone. kb/Work PB2740.
       >>IF 1 = 0
       >>TURN EC-NOSUCH CHECKING ON
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2740N01.
       PROCEDURE DIVISION.
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb595_turn_inside_format3_perform
*> rules: [SR-7.3.25.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:7.3.25.3 SR5, whole: "A TURN directive shall not be specified within an exception processing
      *> PERFORM statement." Owner decision D20 (2026-07-19) settles the treatment: a FLAT ban — the whole
      *> statement, imperative-statement-1 included — reported as a SUPPRESSIBLE conformance warning
      *> (COBOL2187), with the program still compiling and still running, because §2023:4.2.2 requires for a
      *> violation of the syntax rules only "a warning mechanism that optionally may be invoked by the user at
      *> compile time to indicate violations of the general formats" (kb/Work PB595).
      *>
      *> THIS GOLDEN IS THE "STILL COMPILES, STILL RUNS" HALF of that decision — the half a negative fixture
      *> cannot witness, because the program is ACCEPTED. The warning TEXT and its clause per directive word are
      *> pinned by unit:ExceptionCheckingPerformDirectiveBanDriftTests.
      *>
      *> LEG 1 — the banned directive is written inside imperative-statement-1, and the statement's OWN semantics
      *> are unaffected: §2023:14.9.28.4 GR14 sentence 1 implicitly enables checking for the WHEN-named exception over
      *> imperative-statement-1 ("If checking for exception-name-1 … is not enabled for imperative-statement-1 by
      *> a TURN directive, an implicit TURN directive … is assumed before the first statement in
      *> imperative-statement-1"), so the STRING overflow raises EC-OVERFLOW-STRING and GR17 executes
      *> imperative-statement-2. Expected: L1=WHEN. It FAILS if the D20 warning were implemented as a REJECTION
      *> (no output at all), or if the diagnostic suppressed the statement's semantics.
      *>
      *> LEG 2 — execution continues past END-PERFORM to the end of the run unit. Expected: L2=CONTINUED. It
      *> FAILS if the violation aborted the compile or the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB595TURNINF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
       >>TURN EC-OVERFLOW-STRING CHECKING ON
               STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-D
           WHEN EC-OVERFLOW-STRING
               DISPLAY "L1=WHEN"
           END-PERFORM.
           DISPLAY "L2=CONTINUED".
           GOBACK.
END PROGRAM PB595TURNINF3.
