*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb332_use_ec_after_optional
*> rules: [FMT-14.9.49.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> !! AFTER IS AN OPTIONAL WORD OF USE FORMAT 3 TOO (kb/Work PB332).
      *> ISO 14.9.49.2 Format 3 prints `USE AFTER { EXCEPTION CONDITION | EC } ...` with USE,
      *> EXCEPTION, CONDITION, EC and FILE UNDERLINED and AFTER NOT underlined - measured off the
      *> PDF's vector rectangles and confirmed on the 600 dpi render of printed folio 774; the
      *> transcription's own figure notes for Formats 3 and 4 record the same measurement. 5.2.3
      *> makes a non-underlined uppercase word an OPTIONAL word and 8.3.2.4.3 says it "may be
      *> specified at the user's option with no effect on the semantics of the format". Both
      *> declaratives below therefore omit AFTER; both were COBOL0001 until PB332.
      *> 14.9.49.3 SR12: "EC is synonymous with EXCEPTION CONDITION", so H2 exercises the short
      *> form of the same format with the same word omitted.
      *> DERIVATION - each expected line follows from the rules, nothing from the compiler.
      *>  . 8.4.3.3.4: a reference modification whose leftmost position exceeds the item's length
      *>    sets EC-BOUND-REF-MOD; WS-X is 5 positions and the reference is (7:2). Table 13 makes it
      *>    fatal, so under >>TURN ... CHECKING ON the declarative is selected (14.9.49.4 GR6 c)).
      *>  . 8.4.2.3.4 GR2: a subscript "greater than the highest permissible occurrence number" sets
      *>    EC-BOUND-SUBSCRIPT; T has 3 occurrences and IDX is 5.
      *>  . 15.33: FUNCTION EXCEPTION-STATUS returns the name of the exception condition that exists,
      *>    so each handler prints the EC name that selected it - which is what proves the AFTER-less
      *>    spelling bound to the right declarative rather than merely parsing.
      *>  . 14.9.33.4 GR2 a): RESUME AT NEXT STATEMENT returns control to the statement following the
      *>    one that raised the condition, so both AFTER- lines are reached and neither MOVE stored.
      >>TURN EC-BOUND-REF-MOD CHECKING ON
      >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332UEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 WS-Y PIC X(2) VALUE "??".
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H1 SECTION.
           USE EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H1-P.
           DISPLAY "H1=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       H2 SECTION.
           USE EC EC-BOUND-SUBSCRIPT.
       H2-P.
           DISPLAY "H2=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-X (7:2) TO WS-Y.
           DISPLAY "AFTER-1=[" WS-Y "]".
           MOVE T (IDX) TO R.
           DISPLAY "AFTER-2=[" R "]".
           GOBACK.
END PROGRAM PB332UEC.
*>--- test
*> id: pb326_flow_report_cross_report
*> rules: [GR-14.9.49.4-1, GR-14.9.49.4-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.4 GR10 — THE SCOPE OF "the range of a declarative procedure".  GR10 attaches no element
      *> qualifier to the range, where its nearest neighbour §2023:14.9.18.4 GR6 attaches one explicitly for
      *> EC-FLOW-GLOBAL-GOBACK ("… and that USE statement is specified in the same program as the GOBACK
      *> statement").  The standard says "the same program" when it means it, and it does not say "the same
      *> report" anywhere.  So a GENERATE executed inside report R-A's USE BEFORE REPORTING procedure is inside
      *> the range EVEN WHEN IT NAMES A DIFFERENT REPORT — which a per-report flag would miss.  This program is
      *> the arm that a report-scoped guard passes and a correct one does not (kb/Work PB326).
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  Both reports are OPENed and INITIATEd.  GENERATE DET-A presents
      *> DET-A, running BR-P first (§2023:14.9.49.4 GR8/GR9d); BR-P PERFORMs GEN-B, whose GENERATE DET-B is inside
      *> the range: EC-FLOW-REPORT is raised (HANDLED=), the GENERATE is unsuccessful, and R-B's state is
      *> unchanged — so R-B has still had NO successful GENERATE.  TERMINATE R-B therefore takes §2023:14.9.46.4 GR2
      *> ("no report group is processed at all") and R-B's file is still empty at that point.  Back in MAIN,
      *> OUTSIDE every declarative, WS-N is set to 7 and R-B is re-INITIATEd and GENERATEd normally — the proof
      *> that the range was LEFT (the guard is a bracket, not a latch).  Expected: HANDLED=EC-FLOW-REPORT,
      *> N=1 (BR-P ran exactly once), DONE, and R-B's file holding EXACTLY ONE line, B=7.
      >>TURN EC-FLOW-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB326XREP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "pb326-xrep-a.rpt".
           SELECT RB ASSIGN TO "pb326-xrep-b.rpt".
           SELECT RBACK ASSIGN TO "pb326-xrep-b.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RA REPORT IS R-A.
       FD RB REPORT IS R-B.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-A PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "A=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       RD R-B PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "B=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           ADD 1 TO WS-N.
           PERFORM GEN-B.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-REPORT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       GEN-B.
           GENERATE DET-B.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RA.
           OPEN OUTPUT RB.
           INITIATE R-A.
           INITIATE R-B.
           GENERATE DET-A.
           TERMINATE R-A.
           TERMINATE R-B.
           DISPLAY "N=" WS-N.
           MOVE 7 TO WS-N.
           INITIATE R-B.
           GENERATE DET-B.
           TERMINATE R-B.
           CLOSE RA.
           CLOSE RB.
           DISPLAY "DONE".
      *> R-B's content, blank lines skipped — the vertical placement of a report group is a separate question
      *> (kb/Work PB484) and this program deliberately does not depend on it.
       READ-BACK.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       IF RB-REC NOT = SPACES
                           DISPLAY RB-REC
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM PB326XREP.
*>--- test
*> id: pb326_ec_flow_report
*> rules: [GR-14.9.49.4-10]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.4 GR10: "If a GENERATE, INITIATE, or TERMINATE statement is executed within the range of
      *> a declarative procedure whose USE statement contains the BEFORE REPORTING phrase, the EC-FLOW-REPORT
      *> exception condition is set to exist, the result of the execution of the GENERATE, INITIATE, or
      *> TERMINATE statement is unsuccessful, and the state of the report is unchanged."
      *>
      *> The CHECKED half (its unconditional twin, at the edition with no >>TURN at all, is
      *> 85/pb326_flow_report_unconditional).  Table 13 makes EC-FLOW-REPORT Fatal, so under
      *> >>TURN … CHECKING ON the format-3 declarative runs and RESUME AT NEXT STATEMENT (§2023:14.9.33) returns to
      *> the statement after the nested GENERATE — i.e. back into the BEFORE REPORTING procedure, which then
      *> completes normally and the outer presentation proceeds.
      *>
      *> The program is legal: §2023:14.9.49.3 SR10 forbids GENERATE/INITIATE/TERMINATE only "in a paragraph within a
      *> USE BEFORE REPORTING procedure", and GEN-P is a paragraph of a DIFFERENT declarative section, which SR4
      *> expressly lets BR-P reach with a PERFORM.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  The single GENERATE presents DET-1; §2023:14.9.49.4 GR8/GR9d run BR-P
      *> just before the group's LINE clauses are processed.  BR-P sets WS-N to 1 and PERFORMs GEN-P, whose
      *> GENERATE is inside the range: EC-FLOW-REPORT is raised (the declarative prints HANDLED=), the GENERATE
      *> is unsuccessful and the report's state is unchanged.  The outer presentation then composes DET-1 with
      *> WS-N = 1.  Expected, in execution order: HANDLED=EC-FLOW-REPORT, N=1, and EXACTLY ONE detail line D=1.
      >>TURN EC-FLOW-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB326FLOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb326-flow.rpt".
           SELECT RBACK ASSIGN TO "pb326-flow.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-FLOW.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 WS-N   PIC 9 VALUE 0.
       01 WS-EOF PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-FLOW PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-1.
       BR-P.
           ADD 1 TO WS-N.
           IF WS-N < 3
               PERFORM GEN-P
           END-IF.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-REPORT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       GEN-P.
           GENERATE DET-1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R-FLOW.
           GENERATE DET-1.
           TERMINATE R-FLOW.
           CLOSE RPT.
           DISPLAY "N=" WS-N.
      *> The report content, blank lines skipped — the vertical placement of a report group is a separate
      *> question (kb/Work PB484) and this program deliberately does not depend on it.
       READ-BACK.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END
                       IF RB-REC NOT = SPACES
                           DISPLAY RB-REC
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM PB326FLOW.
*>--- test
*> id: pb366-use-exception-object-85
*> rules: [GR-14.9.49.4-14]
*> portable: unverified
*>---
      *> The COBOL-2002 edition gate on USE AFTER EXCEPTION OBJECT (Format 4,
      *> ISO §2023:14.9.49.2) - COBOL0876.  The positive twin
      *> conformance-suite/cases/14.9.49-USE/pb366_use_exception_object_factory.cob proves
      *> the SAME source is accepted and selects its declaratives at 2002,
      *> 2014 and 2023; this fixture holds the gating diagnostic at 85.
      *> kb/Work PB366.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB366B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBGBASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BASE-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PBGBASE.
       BASE-P.
           DISPLAY "BASE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET U TO PBGBASE.
           RAISE U.
           DISPLAY "AFTER-1".
           STOP RUN.
       END PROGRAM PB366B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBGBASE.
       END CLASS PBGBASE.
*>--- test
*> id: pb366_use_exception_object_factory
*> rules: [GR-14.9.49.4-14]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB366A.
      *> ISO/IEC 1989:2023 §2023:14.9.49.4 GR14a: "If object-class-name-1 is
      *> specified and the exception object that was raised is a factory
      *> object or instance object of object-class-name-1 or of a subclass
      *> of object-class-name-1, the associated declarative is executed and
      *> no other declaratives are executed".  ONE clause, BOTH object
      *> kinds.  The five RAISEs below walk every arm of that sentence;
      *> §2023:14.6.13.1.5 supplies the tail ("If there is no associated
      *> declarative, execution continues as specified in the RAISE
      *> statement"), so every arm prints its AFTER-n marker.  kb/Work PB366.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBFBASE
           CLASS PBFSUB
           CLASS PBFKID
           CLASS PBFOTH
           CLASS PBFNON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OTH-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PBFOTH.
       OTH-P.
           DISPLAY "OTH-HANDLER".
       SUB-SEC SECTION.
           USE AFTER EO PBFSUB.
       SUB-P.
           DISPLAY "SUB-HANDLER".
       BASE-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PBFBASE.
       BASE-P.
           DISPLAY "BASE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> 1. SET U TO PBFBASE is the FACTORY object of PBFBASE (§2023:14.9.39.3
      *> SR13).  OTH no; SUB no (a superclass is not a subclass); BASE
      *> matches on GR14a's "factory object ... of object-class-name-1".
           SET U TO PBFBASE.
           RAISE U.
           DISPLAY "AFTER-1".
      *> 2. The FACTORY object of PBFSUB matches SUB-SEC, and BASE-SEC also
      *> qualifies - GR14 selects by SOURCE ORDER and "no other
      *> declaratives are executed", so only SUB-HANDLER runs.
           SET U TO PBFSUB.
           RAISE U.
           DISPLAY "AFTER-2".
      *> 3. The FACTORY object of PBFKID, a subclass of PBFBASE that names
      *> no declarative of its own: GR14a's "or of a subclass of
      *> object-class-name-1", reached through a FACTORY object.
           SET U TO PBFKID.
           RAISE U.
           DISPLAY "AFTER-3".
      *> 4. An INSTANCE object of PBFSUB - the other half of GR14a's one
      *> clause, and the regression guard on the arm that already worked.
           INVOKE PBFSUB "NEW" RETURNING U.
           RAISE U.
           DISPLAY "AFTER-4".
      *> 5. The FACTORY object of PBFNON: no USE names PBFNON or a
      *> superclass of it, so no declarative is selected and §2023:14.6.13.1.5
      *> continues at the statement after the RAISE.
           SET U TO PBFNON.
           RAISE U.
           DISPLAY "AFTER-5".
           GOBACK.
       END PROGRAM PB366A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBFBASE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PBFBASE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBFSUB INHERITS FROM PBFBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBFBASE.
       END CLASS PBFSUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBFKID INHERITS FROM PBFBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PBFBASE.
       END CLASS PBFKID.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBFOTH.
       END CLASS PBFOTH.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBFNON.
       END CLASS PBFNON.
*>--- test
*> id: pb6909_use_exception_object_base
*> rules: [GR-14.9.49.4-14]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6909B.
      *> ISO/IEC 1989:2023 §2023:14.9.49.3 SR16: "Object-class-name-1
      *> shall be the name of a class specified in the REPOSITORY
      *> paragraph", and §2023:16.1 provides the standard class BASE, so
      *> USE AFTER EXCEPTION OBJECT BASE is legal.  §2023:14.9.49.4 GR14a
      *> selects it for "a factory object or instance object of
      *> object-class-name-1 or of a subclass of object-class-name-1".
      *> BASE's halves are the runtime's types, which the module does not
      *> declare (kb/Work PB6909 review R1-1).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PBBKID
           CLASS PBBNON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BASE-SEC SECTION.
           USE AFTER EXCEPTION OBJECT BASE.
       BASE-P.
           DISPLAY "BASE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> 1. An INSTANCE object of PBBKID, a subclass of BASE.
           INVOKE PBBKID "NEW" RETURNING U.
           RAISE U.
           DISPLAY "AFTER-1".
      *> 2. The FACTORY object of PBBKID: a factory object of a
      *> subclass of BASE.
           SET U TO PBBKID.
           RAISE U.
           DISPLAY "AFTER-2".
      *> 3. The FACTORY object of PBBNON, which does not inherit from
      *> BASE: no declarative is selected, and §2023:14.6.13.1.5
      *> continues at the statement after the RAISE.
           SET U TO PBBNON.
           RAISE U.
           DISPLAY "AFTER-3".
           GOBACK.
       END PROGRAM PB6909B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBBKID INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PBBKID.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBBNON.
       END CLASS PBBNON.
*>--- test
*> id: pb368_flow_use_reentrancy
*> rules: [GR-14.9.49.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.4 GR2 (ALL FORMATS) — "During the execution of a
      *> USE procedure, if a statement raises an exception condition
      *> that would cause the execution of a USE procedure that had
      *> previously been activated and had not yet returned control to
      *> the activating entity, the EC-FLOW-USE exception condition is
      *> set to exist."
      *>
      *> THE RAISE IS THE RULE'S WHOLE NORMATIVE CONTENT.  Declining to
      *> re-enter the active USE procedure is what an implementation has
      *> to do anyway (§2023:14.6.13.1.3 #8 governs it when checking is off);
      *> the condition is what lets a program SEE its own declarative
      *> recursion, and without it the Table 13 (§2023:14.6.13.1.6) Fatal
      *> default — "EC-FLOW-USE | Fatal | A USE statement caused another
      *> to be executed" — can never fire either.  kb/Work PB368.
      *>
      *> WHAT THIS PROGRAM PINS.  MAIN's OPEN of an absent file sets I-O
      *> status 35, which selects the file-scoped format-1 declarative D1
      *> (GR3 a) / GR6 a)).  D1 then OPENs the SAME file, whose failure
      *> would select D1 again — D1 has not returned control — so GR2
      *> sets EC-FLOW-USE.  Checking for it is enabled by the >>TURN
      *> directive (§2023:14.6.13.1.1: "it is raised only if checking for that
      *> exception condition is enabled"), so §2023:14.6.13.1.3 #5 applies and
      *> the GR3 e) tier — a format-3 USE whose exception-name-1 is a
      *> level-3 name matching the raised condition — selects DFU.
      *> FUNCTION EXCEPTION-STATUS (§2023:15.32.3) inside DFU names the
      *> condition that selected it.  DFU's RESUME AT NEXT STATEMENT
      *> (§2023:14.9.33.4 GR2) returns control to the statement following the
      *> inner OPEN, so D1 finishes and MAIN continues — the declarative
      *> did NOT complete normally, which is why #5's "the execution of
      *> the run unit is terminated abnormally" does not apply here.
      *> (The no-declarative default is the #7 termination, pinned by
      *> FlowUseReentrancyTests.)
      *>
      *> FS1 reads 35 after the inner OPEN because the inner OPEN failed
      *> on the same absent file (§2023:9.1.13.1 — permanent error, optional
      *> file not present).
      *>
      *> EDITION: the exception-condition machinery this needs — the
      *> >>TURN directive (§2023:7.3.25), the format-3 USE (§2023:14.9.49.2), the
      *> RESUME statement (§2023:14.9.33) and the EC-FLOW-USE name itself —
      *> is a COBOL-2002 introduction; the REJECT half below it is
      *> conformance:cases/14.9.49-USE/pb368-flow-use-name-below-2002.
       >>TURN EC-FLOW-USE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB368FU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb368fu-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC   PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1      PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "D1-ENTER".
           OPEN INPUT F1.
           DISPLAY "D1-EXIT FS=" FS1.
       DFU SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       DFU-P.
           DISPLAY "FLOW-USE-HANDLER " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN INPUT F1.
           DISPLAY "AFTER FS=" FS1.
           GOBACK.
END PROGRAM PB368FU.
*>--- test
*> id: pb367b_nonfatal_runtime_dispatch
*> rules: [GR-14.9.49.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367b - AN ENABLED NONFATAL CONDITION RAISED AT A RUNTIME SITE SELECTS ITS USE
      *> DECLARATIVE. Every condition below is detected inside the runtime, not by a guard the emitter
      *> could place around a statement: an untranslatable code unit deep inside an expression, a
      *> dynamic-capacity table growing under a receiving subscript, an inverted THROUGH range in a
      *> condition, a dynamic-length resize. Each used to set the last exception status and RETURN, so
      *> FUNCTION EXCEPTION-STATUS saw the raise and the declarative never ran.
      *>
      *> THE RULE, AND WHERE EACH EXPECTED LINE COMES FROM:
      *>  . 14.6.13.1.4 - "If checking for that exception condition is enabled, processing of the
      *>    statement is interrupted and one of the following occurs in the order specified: ...
      *>    3) If there is an applicable USE statement in the source unit that specifies the
      *>    exception-name associated with the exception condition or an exception-name of a higher
      *>    level in the same hierarchy, the associated declarative is executed. If execution of the
      *>    declarative completes normally, execution continues as specified in the rules for normal
      *>    execution." So each declarative below RUNS (the *-DECL line), and then the statement
      *>    finishes under its own rules - which each condition's own clause names outright:
      *>  . 8.5.1.9.6 GR1 - the implicit growth past the expected capacity raises EC-BOUND-OVERFLOW on
      *>    the FIRST crossing only; the growth itself proceeds (8.5.1.9.5), so WS-E (5) holds 22.
      *>  . 14.7.8 GR2 - "the EC-RANGE-INVALID exception condition is set to exist, and, upon
      *>    completion of any exception processing, execution proceeds as if the range of values were
      *>    empty", so the IF takes its ELSE branch AFTER the declarative has run.
      *>  . 14.9.39 Format 16 GR37 - a value that is not nonnegative sets the length to 0 and raises
      *>    EC-STORAGE-NOT-AVAIL, so FUNCTION LENGTH answers 0 after the declarative.
      *>  . 15.19.4 rule 3 / CONFORMANCE.md item 209 - a code unit with no one-byte image in the
      *>    8-bit usage-DISPLAY serialization is replaced by the substitution character and
      *>    EC-DATA-CONVERSION is raised, so CONVERT ... HEX answers "3F" (the hexadecimal image of
      *>    '?') after the declarative.
      *>  . 14.6.13.1.1 - "All exception status indicators are cleared at the beginning of the
      *>    execution of any statement", but the LAST EXCEPTION STATUS persists until the next raise
      *>    or SET LAST EXCEPTION TO OFF (14.9.39 Format 13), which is why each EC[...] line below
      *>    shows the name just raised.
      *>  . The four declaratives are selected by 14.9.49.4 GR3 e) - format 3, no file-name-2, a
      *>    level-3 exception-name - and each completes normally (14.6.13.1.2: no EXIT PROGRAM,
      *>    GOBACK, RESUME or STOP, and no fatal exception).
      *> Every value here is COMPUTED FROM THOSE RULES, not from a run.
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
      >>TURN EC-RANGE-INVALID CHECKING ON
      >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
      >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367BNFD.
      *> INV-RANGE is ordered IN a LOCALE alphabet: §2023:13.18.63.3 SR26 refuses an inverted range whose runtime
      *> collating sequence is known (COBOL2961, kb/Work PB552), and a locale's is not.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       01 WS-C  PIC X VALUE "M".
          88 INV-RANGE VALUE "Z" THRU "A" IN LOC.
       01 WS-D  PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 WS-NEG PIC S9 VALUE -1.
       01 WS-N  PIC 9(2).
       01 WS-X  PIC X(1).
       01 WS-H  PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BO SECTION.
           USE AFTER EC EC-BOUND-OVERFLOW.
       D-BO-P.
           DISPLAY "BO-DECL".
       D-RI SECTION.
           USE AFTER EC EC-RANGE-INVALID.
       D-RI-P.
           DISPLAY "RI-DECL".
       D-SNA SECTION.
           USE AFTER EC EC-STORAGE-NOT-AVAIL.
       D-SNA-P.
           DISPLAY "SNA-DECL".
       D-DC SECTION.
           USE AFTER EC EC-DATA-CONVERSION.
       D-DC-P.
           DISPLAY "DC-DECL".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> 8.5.1.9.6 GR1: 5 is the first implicit crossing of the expected capacity 4.
           MOVE 22 TO WS-E (5).
           DISPLAY "BO-VAL=" WS-E (5) " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> 14.7.8 GR2: "Z" collates after "A", so the range is empty - the ELSE branch runs.
           IF INV-RANGE DISPLAY "RI-TRUE" ELSE DISPLAY "RI-FALSE" END-IF.
           DISPLAY "RI-EC[" FUNCTION EXCEPTION-STATUS "]".
      *> 14.9.39 Format 16 GR37: -1 is not nonnegative - the length becomes 0.
           MOVE "ABCDE" TO WS-D.
           SET SIZE OF WS-D TO WS-NEG.
           MOVE FUNCTION LENGTH (WS-D) TO WS-N.
           DISPLAY "SNA-LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> 15.19.4 rule 3: U+0160 has no one-byte image - '?' (X"3F") is substituted.
           MOVE FUNCTION DISPLAY-OF (FUNCTION CHAR-NATIONAL (353)) TO WS-X.
           MOVE FUNCTION CONVERT (WS-X ANUM ANUM HEX) TO WS-H.
           DISPLAY "DC-HEX=" WS-H " EC[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM PB367BNFD.
*>--- test
*> id: pb367b_use_selection_tiers
*> rules: [GR-14.9.49.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367b - THE 14.9.49.4 GR3 SELECTION TIERS, AND TIER ORDER BEATING SOURCE ORDER.
      *> GR3: "A declarative is selected for execution by analyzing the USE statements in the source element in
      *> the order in which they are specified. The first declarative that satisfies the selection criteria is
      *> executed and no other declaratives are executed. ... Otherwise, the following rules are applied in
      *> order: ... c) All format 3 USE statements in which file-name-2 is specified and exception-name-2 is a
      *> level-3 exception-name are examined. ... d) ... file-name-2 is specified and exception-name-2 is a
      *> level-2 exception-name ... e) ... file-name-2 is not specified and exception-name-1 is a level-3
      *> exception-name ... f) ... file-name-2 is not specified and exception-name-1 is a level-2 exception-name
      *> ... g) Any format 3 USE statements in which file-name-2 is not specified and exception-name-1 is a
      *> level-1 exception-name ...". Each tier ends "If no qualifying USE statement is found, the USE
      *> statements in the source element are examined AGAIN" - so the tiers are a cascade over the WHOLE
      *> declarative set, and a later-declared declarative in an earlier TIER beats an earlier-declared one in a
      *> later tier. The six declaratives below are written in the reverse of the tier order precisely so that
      *> source order cannot produce these answers.
      *>
      *> EXPECTED LINES, DERIVED FROM THE RULES:
      *>  . 14.6.13.1.6 Table 13 / 14.6.13.1.1 - EC-I-O is a level-2 name, EC-I-O-AT-END a level-3 name under
      *>    it; EC-BOUND is level-2 with EC-BOUND-OVERFLOW under it; EC-ALL is the single level-1 name.
      *>  . READ F1 past the end: 9.1.13 gives I-O status 10 and, with checking on, EC-I-O-AT-END is raised
      *>    (9.1.13.1). Tier c) finds D-C (EC-I-O-AT-END FILE F1) - the LAST declarative in source order =>
      *>    TIER-C. 14.9.49.4 GR12 b) then returns control after the READ (status 10 is not fatal).
      *>  . READ F2 past the end: no tier-c candidate names F2, so the cascade re-examines and tier d) finds
      *>    D-D (EC-I-O FILE F2) => TIER-D.
      *>  . READ F3 past the end: no file-scoped candidate names F3; tier e) finds D-E (EC-I-O-AT-END) =>
      *>    TIER-E.
      *>  . MOVE 22 TO WS-E (5): 8.5.1.9.6 GR1 raises the nonfatal EC-BOUND-OVERFLOW on the first implicit
      *>    crossing of the expected capacity 4. No declarative names that level-3 name, so tiers c/d/e find
      *>    nothing and tier f) finds D-F (EC-BOUND) => TIER-F. The declarative completes normally and the
      *>    growth proceeds, so WS-E (5) holds 22 (this is also the row that proves the RUNTIME-site raise
      *>    reaches the tiers at all - kb/Work PB367b).
      *>  . IF INV-RANGE: 14.7.8 GR2 raises the nonfatal EC-RANGE-INVALID for a THROUGH range whose
      *>    starting value collates after its ending value. Nothing names EC-RANGE-INVALID or EC-RANGE, so the
      *>    cascade reaches tier g), where BOTH D-G1 and D-G2 qualify: GR3's "in the order in which they are
      *>    specified" and "the first declarative that satisfies the selection criteria is executed and no
      *>    other declaratives are executed" select D-G1 => TIER-G1 and no TIER-G2 line. Execution then
      *>    proceeds as if the range were empty (rule 2), so the ELSE branch runs.
      *>  . 14.9.49.3 SR14 bounds the duplication that is illegal - "The same pair of exception-name-2 and
      *>    file-name-2 shall not be specified in more than one USE statement within the same procedure
      *>    division" - and says nothing about exception-name-1, which is why two EC-ALL declaratives are legal
      *>    source and why GR3 has to say which of them wins.
      >>TURN EC-I-O-AT-END CHECKING ON
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
      >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367BTIER.
       ENVIRONMENT DIVISION.
      *> INV-RANGE is ordered IN a LOCALE alphabet: §2023:13.18.63.3 SR26 refuses an inverted range whose runtime
      *> collating sequence is known (COBOL2961, kb/Work PB552), and a locale's is not.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb367b-tier1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb367b-tier2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "pb367b-tier3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       FD F2.
       01 F2-REC PIC X(3).
       FD F3.
       01 F3-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       01 WS-C  PIC X VALUE "M".
          88 INV-RANGE VALUE "Z" THRU "A" IN LOC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-G1 SECTION.
           USE AFTER EC EC-ALL.
       D-G1-P.
           DISPLAY "TIER-G1".
       D-G2 SECTION.
           USE AFTER EC EC-ALL.
       D-G2-P.
           DISPLAY "TIER-G2".
       D-F SECTION.
           USE AFTER EC EC-BOUND.
       D-F-P.
           DISPLAY "TIER-F".
       D-E SECTION.
           USE AFTER EC EC-I-O-AT-END.
       D-E-P.
           DISPLAY "TIER-E".
       D-D SECTION.
           USE AFTER EC EC-I-O FILE F2.
       D-D-P.
           DISPLAY "TIER-D".
       D-C SECTION.
           USE AFTER EC EC-I-O-AT-END FILE F1.
       D-C-P.
           DISPLAY "TIER-C".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3.
           WRITE F1-REC FROM "AAA".
           WRITE F2-REC FROM "BBB".
           WRITE F3-REC FROM "CCC".
           CLOSE F1 F2 F3.
           OPEN INPUT F1 F2 F3.
           READ F1.
           READ F1.
           DISPLAY "AFTER-F1".
           READ F2.
           READ F2.
           DISPLAY "AFTER-F2".
           READ F3.
           READ F3.
           DISPLAY "AFTER-F3".
           CLOSE F1 F2 F3.
           MOVE 22 TO WS-E (5).
           DISPLAY "AFTER-BO=" WS-E (5).
           IF INV-RANGE DISPLAY "RI-TRUE" ELSE DISPLAY "RI-FALSE" END-IF.
           GOBACK.
END PROGRAM PB367BTIER.
*>--- test
*> id: pb367_use_procedure_is_the_section_ec_io
*> rules: [GR-14.9.49.4-3, GR-14.9.49.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367 - the EC-I-O arm. USE format 3 whose exception-name BEGINS WITH EC-I-O is selected
      *> and returned through a DIFFERENT generated selector than the format-1 file/mode one and than the
      *> plain EC dispatcher (the __IoCheckEc path, 14.9.49.4 GR12 rather than GR7 or GR13), and it took the
      *> same shape-derived handler end - so it gets its own witness. The general case, the format-1 and
      *> plain-format-3 arms and the full derivation are in
      *> conformance-suite/cases/14.6.3-Explicit-and-implicit-transfers-of-control/pb367_use_procedure_is_the_section.cob.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>  . The second READ hits the end of the file with no AT END phrase; 9.1.13 sets I-O status 10 and, with
      *>    checking enabled, raises EC-I-O-AT-END, which 14.9.49.4 GR3 e) matches to D1 (a level-3 name, no
      *>    FILE phrase).
      *>  . 14.9.49.3 SR1 - "The remainder of the section shall consist of zero, one, or more procedural
      *>    paragraphs that define the procedures to be used": the use procedure is D1-P1, D1-EX, D1-P2 and
      *>    D1-LAST, all of them => IO-A FS=10 / IO-B. 14.9.14.4 GR1 makes the bare EXIT a no-op.
      *>  . 14.9.14.4 GR7 - D1-LAST's EXIT SECTION passes control "to an unnamed empty paragraph immediately
      *>    following the last paragraph of the current section, preceding any return mechanisms for that
      *>    section", so D1-TAIL never runs and the USE return mechanism fires.
      *>  . 14.9.49.4 GR12 - "control is transferred to the invoking routine in the input-output control
      *>    system", and then GR12 b): the I-O status does not indicate a fatal EC-I-O condition, so control is
      *>    returned to an implicit CONTINUE following the READ => AFTER-READ FS=10.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367EIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb367-ecio.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EC EC-I-O-AT-END.
       D1-P1.
           DISPLAY "IO-A FS=" FS1.
       D1-EX.
           EXIT.
       D1-P2.
           DISPLAY "IO-B".
       D1-LAST.
           EXIT SECTION.
       D1-TAIL.
           DISPLAY "IO-TAIL-MUST-NOT-RUN".
           GOBACK.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           WRITE F1-REC FROM "AAA".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           READ F1.
           DISPLAY "AFTER-READ FS=" FS1.
           CLOSE F1.
           GOBACK.
END PROGRAM PB367EIO.
*>--- test
*> id: pb344_use_mode_read_exception_2002
*> rules: [GR-14.9.49.4-6, DOC-A.1-218]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.49.4 GR6 b)–e) — the open-mode-scoped declarative, "for any file open in the input mode or in
      *>    the process of being opened in the input mode" and its OUTPUT / I-O / EXTEND siblings.  (R1..R4)
      *>  9.1.13.1 — the I-O status is set before the declarative runs; '47' is a READ attempted on a file not
      *>    open in the input or I-O mode (R1), '10' the at end condition (R2), '46' a sequential READ with no
      *>    valid next record after an unsuccessful one (R3), '35' a failed OPEN INPUT of a file that is not
      *>    present and not optional (R4).
      *>  14.9.30.4 GR24 a) — the at end condition's '10'.                                             (R2)
      *>
      *> EDITIONS - R1..R4 ARE IDENTICAL AT 85, 2002, 2014 AND 2023, and that is the DETERMINATION this
      *> program pins (kb/Work PB344).  Annex E.2 item 19 b) reads "READ processing.  If an exception that is
      *> not an invalid key or at end occurs, any declarative that specifies INPUT or I-O would not have been
      *> executed.  It will now be executed", which read as a behaviour change would make R1 and R3
      *> edition-dependent.  It is not one.  Annex E is INFORMATIVE, E.1 scopes it to "a list of the
      *> substantive changes between the previous COBOL standard and this Working Draft International
      *> Standard" - ONE prior edition - and its own justification says the previous standard "was not clear
      *> or missing processing of some I-O exceptions", each sub-item adding "This appears to be an error in
      *> previous standards".  A silence is not a prohibition.  For the 1985 edition the behaviour is fixed
      *> the other way by that edition's own validation suite: NIST CCVS SQ122A/SQ136A/SQ137A/SQ138A require
      *> the INPUT declarative to run for a '46' READ and SQ148A the OUTPUT one for a '47' READ - SQ137A
      *> fails with the literal remark "INPUT DECLARATIVE NOT EXECUTED" against ANSI X3.23-1985 VII-2 1.3.5,
      *> VII-51 4.6.4(5).  GR6's open-mode tier is therefore edition-invariant and all four copies of this
      *> program expect the same lines.  VERSION_CHANGE_REFERENCE row 26.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344R02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344r02f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT H ASSIGN TO "pb344r02h.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS H-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(4).
          05 F-V PIC X(6).
       FD H.
       01 H-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 H-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-OUT-P.
           DISPLAY "DECL-OUT".
       END DECLARATIVES.
       MAIN SECTION.
       M-R1.
      *> R1 — a READ on a file open in the OUTPUT mode: '47', an exception that is neither at end nor
      *>      invalid key.
           OPEN OUTPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R1=" F-ST
           CLOSE F.
       M-R2.
      *> R2 — the AT END family with no AT END phrase written: the tier runs at EVERY edition.
           OPEN INPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R2=" F-ST.
       M-R3.
      *> R3 — a further sequential READ after the unsuccessful one: '46', again neither at end nor invalid key.
           READ F NEXT RECORD END-READ
           DISPLAY "R3=" F-ST
           CLOSE F.
       M-R4.
      *> R4 — a FAILED OPEN INPUT: not a READ, so the tier runs at every edition, through GR6 b)'s
      *>      "in the process of being opened in the input mode" half.
           OPEN INPUT H
           DISPLAY "R4=" H-ST
           GOBACK.
END PROGRAM PB344R02.
*>--- test
*> id: pb344_use_mode_read_exception_2014
*> rules: [GR-14.9.49.4-6, DOC-A.1-218]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB344 — the ISO edition the compilation targets reaches the file connectors and the
      *> generated USE-declarative selector.  Until PB344 no edition reached either, so the 2023 rules
      *> were served to --std 85, 2002 and 2014 as well.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.49.4 GR6 b)–e) — the open-mode-scoped declarative, "for any file open in the input mode or in
      *>    the process of being opened in the input mode" and its OUTPUT / I-O / EXTEND siblings.  (R1..R4)
      *>  9.1.13.1 — the I-O status is set before the declarative runs; '47' is a READ attempted on a file not
      *>    open in the input or I-O mode (R1), '10' the at end condition (R2), '46' a sequential READ with no
      *>    valid next record after an unsuccessful one (R3), '35' a failed OPEN INPUT of a file that is not
      *>    present and not optional (R4).
      *>  14.9.30.4 GR24 a) — the at end condition's '10'.                                             (R2)
      *>
      *> EDITIONS - R1..R4 ARE IDENTICAL AT 85, 2002, 2014 AND 2023, and that is the DETERMINATION this
      *> program pins (kb/Work PB344).  Annex E.2 item 19 b) reads "READ processing.  If an exception that is
      *> not an invalid key or at end occurs, any declarative that specifies INPUT or I-O would not have been
      *> executed.  It will now be executed", which read as a behaviour change would make R1 and R3
      *> edition-dependent.  It is not one.  Annex E is INFORMATIVE, E.1 scopes it to "a list of the
      *> substantive changes between the previous COBOL standard and this Working Draft International
      *> Standard" - ONE prior edition - and its own justification says the previous standard "was not clear
      *> or missing processing of some I-O exceptions", each sub-item adding "This appears to be an error in
      *> previous standards".  A silence is not a prohibition.  For the 1985 edition the behaviour is fixed
      *> the other way by that edition's own validation suite: NIST CCVS SQ122A/SQ136A/SQ137A/SQ138A require
      *> the INPUT declarative to run for a '46' READ and SQ148A the OUTPUT one for a '47' READ - SQ137A
      *> fails with the literal remark "INPUT DECLARATIVE NOT EXECUTED" against ANSI X3.23-1985 VII-2 1.3.5,
      *> VII-51 4.6.4(5).  GR6's open-mode tier is therefore edition-invariant and all four copies of this
      *> program expect the same lines.  VERSION_CHANGE_REFERENCE row 26.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344R14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344r14f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT H ASSIGN TO "pb344r14h.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS H-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(4).
          05 F-V PIC X(6).
       FD H.
       01 H-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 H-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-OUT-P.
           DISPLAY "DECL-OUT".
       END DECLARATIVES.
       MAIN SECTION.
       M-R1.
      *> R1 — a READ on a file open in the OUTPUT mode: '47', an exception that is neither at end nor
      *>      invalid key.
           OPEN OUTPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R1=" F-ST
           CLOSE F.
       M-R2.
      *> R2 — the AT END family with no AT END phrase written: the tier runs at EVERY edition.
           OPEN INPUT F
           READ F NEXT RECORD END-READ
           DISPLAY "R2=" F-ST.
       M-R3.
      *> R3 — a further sequential READ after the unsuccessful one: '46', again neither at end nor invalid key.
           READ F NEXT RECORD END-READ
           DISPLAY "R3=" F-ST
           CLOSE F.
       M-R4.
      *> R4 — a FAILED OPEN INPUT: not a READ, so the tier runs at every edition, through GR6 b)'s
      *>      "in the process of being opened in the input mode" half.
           OPEN INPUT H
           DISPLAY "R4=" H-ST
           GOBACK.
END PROGRAM PB344R14.
