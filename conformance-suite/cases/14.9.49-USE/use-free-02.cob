*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb344_use_mode_read_exception_2023
*> rules: [GR-14.9.49.4-6, DOC-A.1-218]
*> accept: [2023]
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
       PROGRAM-ID. PB344R23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb344r23f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               FILE STATUS IS F-ST.
           SELECT H ASSIGN TO "pb344r23h.dat"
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
END PROGRAM PB344R23.
*>--- test
*> id: pb363-generate-in-before-reporting
*> rules: [SR-14.9.49.3-10]
*> portable: unverified
*>---
*> ISO §2023:14.9.49.3 SR10: "The GENERATE, INITIATE, or TERMINATE statements shall not appear in a
*> paragraph within a USE BEFORE REPORTING procedure." (kb/Work PB363.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB363GBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb363gbr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-GRP PIC 9 VALUE 1.
       01 WS-SEQ PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-SEQ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           GENERATE DET-A.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb363-control-item-altered
*> rules: [SR-14.9.49.3-11]
*> portable: unverified
*>---
*> ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure shall not alter the value of any control
*> data item." WS-GRP is the CONTROL clause operand (kb/Work PB363). The legal store into a
*> non-control item is conformance:cases/14.9.49-USE/pb363_before_reporting_legal_store.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB363CIA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb363cia.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-GRP PIC 9 VALUE 1.
       01 WS-SEQ PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-SEQ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           MOVE 2 TO WS-GRP.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb5808-control-item-redefines-altered
*> rules: [SR-14.9.49.3-11]
*> portable: unverified
*>---
*> ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure shall not alter the value of any control
*> data item." (§1985:XIII.4.9.3 SR4 the same.) WS-RED REDEFINES the record that holds the CONTROL clause
*> operand WS-GRP, so the MOVE to it alters WS-GRP's bytes (kb/Work PB5808).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5808CRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5808cra.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          02 WS-GRP PIC 9 VALUE 1.
          02 WS-OTH PIC 9 VALUE 0.
       01 WS-RED REDEFINES WS-REC PIC X(2).
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-OTH.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           MOVE "22" TO WS-RED.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: l1-use-sr14-pair-in-two-statements
*> rules: [SR-14.9.49.3-14]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR14 - "The same pair of exception-name-2 and file-name-2 shall not be
      *> specified in more than one USE statement within the same procedure division." Two
      *> Format-3 USE statements in ONE procedure division each specify the pair
      *> (EC-I-O-AT-END, F1), so the pair is specified in more than one USE statement and the
      *> source shall be rejected. Format 3 arrives with the exception-condition model, so the
      *> rule exists at 2002, 2014 and 2023 and not at 85.
      *> (The accepting complements - the same pair twice inside ONE statement, and a repeated
      *> BARE exception-name-1, which is exception-name-1 and outside this rule - are
      *> conformance-suite/cases/14.9.49-USE/l1_use_sr14_pair_twice_one_statement and
      *> conformance-suite/cases/14.9.49-USE/l1_use_sr14_bare_name_repeated.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1S14N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1s14n-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ONE-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F1.
       ONE-PARA.
           CONTINUE.
       TWO-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F1.
       TWO-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           DISPLAY "ST1=" ST1
           STOP RUN.
*>--- test
*> id: l1_use_sr14_bare_name_repeated
*> rules: [SR-14.9.49.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR14 - "The same pair of exception-name-2 and file-name-2 shall not be
      *> specified in more than one USE statement within the same procedure division." The rule
      *> is scoped to PAIRS. A BARE exception-name in a Format-3 USE is exception-name-1, not
      *> exception-name-2: the §2023:14.9.49.2 Format-3 figure puts exception-name-2 only in the
      *> `exception-name-2 { FILE file-name-2 } ...` alternative, and §2023:14.9.49.4 GR3 splits on
      *> the same axis - c) and d) read "file-name-2 is specified and exception-name-2 ...",
      *> e), f) and g) read "file-name-2 is not specified and exception-name-1 ...". No syntax
      *> rule forbids repeating exception-name-1; GR3 supplies its OUTCOME instead: "A
      *> declarative is selected for execution by analyzing the USE statements in the source
      *> element in the order in which they are specified. The first declarative that satisfies
      *> the selection criteria is executed and no other declaratives are executed."
      *> So this program - two declarative sections whose USE statements both name the bare
      *> EC-I-O-AT-END - is LEGAL, and its OUTPUT is what GR3 prescribes: the FIRST section runs
      *> and the second never does. (The pair-scoped accepting complement is
      *> l1_use_sr14_pair_twice_one_statement; the rejecting half is
      *> conformance-suite/cases/14.9.49-USE/l1-use-sr14-pair-in-two-statements.)
      *> Placed in the 2002 corpus - the earliest edition with Format 3.
      *>
      *> DERIVATION - every expected line follows from the rule text, nothing from the compiler.
      *>  * The >>TURN directive enables the EC-I-O family so a format-3 declarative can be
      *>    selected at all.
      *>  * OPEN OUTPUT of an absent, non-optional file is a normal open (§2023:14.9.27.4 GR4's table,
      *>    OUTPUT row); the WRITE and CLOSE complete successfully.
      *>  * The second READ reaches end of file: §2023:14.9.30.4 GR24a - "The I-O status of the file
      *>    connector associated with file-name-1 is set to '10' to indicate the at end condition,
      *>    and, if enabled, the EC-I-O-AT-END exception condition is set to exist" (§2023:9.1.13.4
      *>    rule 1 a) gives the same 10).
      *>  * Neither USE names a file, so the file-scoped tiers GR3 c) and d) find nothing and the
      *>    search reaches GR3 e) - "All format 3 USE statements in which file-name-2 is not
      *>    specified and exception-name-1 is a level-3 exception-name are examined" -
      *>    EC-I-O-AT-END being a level-3 name. BOTH sections qualify there.
      *>  * GR3's opening sentence decides between them: source order, first match wins, "no
      *>    other declaratives are executed". FIRST-SECT precedes SECOND-SECT, so H1 is
      *>    displayed and H2 is not. WHICH=1 states the same fact in a form a wrong selection
      *>    would change even if the DISPLAY order were somehow preserved.
      *>  * RESUME AT NEXT STATEMENT transfers control to an implicit CONTINUE that "immediately
      *>    follows the end of the statement that was executing when control was transferred to
      *>    the exception processing procedure" (§2023:14.9.33.4 GR2a), so AFTER is reached.
      *>  * "H1 S: EC-I-O-AT-END" also names the condition through §2023:15.33.1's EXCEPTION-STATUS,
      *>    so the line proves WHICH exception selected the first section, not only that it ran.
>>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1S14P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1s14p2-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1   PIC XX VALUE "??".
       01 WHICH PIC 9  VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FIRST-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       FIRST-PARA.
           MOVE 1 TO WHICH
           DISPLAY "H1 S: " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       SECOND-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       SECOND-PARA.
           MOVE 2 TO WHICH
           DISPLAY "H2 S: " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "REC-ONE " TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1 " ST1=" ST1
           READ F1
           DISPLAY "AFTER ST1=" ST1
           CLOSE F1
           DISPLAY "WHICH=" WHICH
           GOBACK.
END PROGRAM L1S14P2.
*>--- test
*> id: l1_use_sr14_pair_twice_one_statement
*> rules: [SR-14.9.49.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR14 - "The same pair of exception-name-2 and file-name-2 shall not be
      *> specified in more than one USE statement within the same procedure division." The
      *> program below writes the pair (EC-I-O-AT-END, F1) twice inside a SINGLE Format-3 USE
      *> statement; one statement is not more than one statement, so the source is LEGAL and
      *> shall compile. It is one of the two ACCEPTING complements of SR14 (the other -
      *> a repeated BARE exception-name-1 - is l1_use_sr14_bare_name_repeated in this same
      *> directory; the rejecting half is
      *> conformance-suite/cases/14.9.49-USE/l1-use-sr14-pair-in-two-statements).
      *> The Format-3 figure (§2023:14.9.49.2, rendered from the printed page) writes the scope as
      *> `exception-name-2 { FILE file-name-2 } ... ...`: the inner braces carry their own
      *> ellipsis, so one entry may name several files and nothing restricts them to being
      *> distinct.
      *> Placed in the 2002 corpus because Format 3 arrives with the exception-condition model:
      *> a green run at --std 2002 proves the acceptance holds at the EARLIEST edition that has
      *> the format, not only at the default one.
      *>
      *> DERIVATION - every expected line follows from the rule text, nothing from the compiler.
      *>  * The >>TURN directive enables checking for the EC-I-O family; without it no format-3
      *>    declarative can be selected (§2023:14.6.13.1: an exception condition is set to exist only
      *>    if the checking for it is enabled).
      *>  * OPEN OUTPUT of an absent, non-optional file is a normal open (§2023:14.9.27.4 GR4's table,
      *>    OUTPUT row) and the WRITE and CLOSE that follow complete successfully.
      *>  * The second READ reaches end of file: §2023:14.9.30.4 GR24a - "The I-O status of the file
      *>    connector associated with file-name-1 is set to '10' to indicate the at end condition,
      *>    and, if enabled, the EC-I-O-AT-END exception condition is set to exist" (§2023:9.1.13.4
      *>    rule 1 a) gives the same 10).
      *>  * The declarative is selected by §2023:14.9.49.4 GR3c - "All format 3 USE statements in
      *>    which file-name-2 is specified and exception-name-2 is a level-3 exception-name are
      *>    examined ... If the exception condition that was raised matches exception-name-2 and
      *>    the exception condition is associated with file-name-2, that declarative is executed."
      *>    EC-I-O-AT-END is a level-3 name and F1 is the file the condition is associated with.
      *>  * FUNCTION EXCEPTION-STATUS "returns an alphanumeric value that is the exception-name
      *>    associated with the last exception status" (§2023:15.33.1), so "S: EC-I-O-AT-END" pins
      *>    WHICH condition selected the declarative rather than merely that some handler ran.
      *>  * RESUME AT NEXT STATEMENT transfers control to an implicit CONTINUE that "immediately
      *>    follows the end of the statement that was executing when control was transferred to
      *>    the exception processing procedure" (§2023:14.9.33.4 GR2a), so "AFTER" is reached.
      *>  * HITS=1 is the falsifiable part: the pair is written twice and the handler shall run
      *>    ONCE - the two spellings are one selection entry, not two declaratives.
>>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1S14P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1s14p1-1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST1  PIC XX VALUE "??".
       01 HITS PIC 9  VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       AT-END-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F1 FILE F1.
       AT-END-PARA.
           ADD 1 TO HITS
           DISPLAY "S: " FUNCTION EXCEPTION-STATUS
           DISPLAY "DECL " HITS " ST1=" ST1
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "REC-ONE " TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1=" R1 " ST1=" ST1
           READ F1
           DISPLAY "AFTER ST1=" ST1
           CLOSE F1
           DISPLAY "HITS=" HITS
           GOBACK.
END PROGRAM L1S14P1.
*>--- test
*> id: pb365-use-eo-not-in-repository
*> rules: [SR-14.9.49.3-16, SR-14.9.49.3-17]
*> portable: unverified
*>---
*> ISO §2023:14.9.49.3 SR16: "Object-class-name-1 shall be the name of a class specified in the REPOSITORY
*> paragraph."  ISO §2023:8.4.6.4 is the general rule it instantiates: "The object-class-name of an object class
*> referenced within a source element shall be either the name of the containing object class definition or
*> declared in the REPOSITORY paragraph of that or a containing source element."
*>
*> THIS PROGRAM HAS NO REPOSITORY PARAGRAPH AT ALL, and its declarative names a class defined later in the
*> SAME compilation group.  Membership of the group is not membership of the REPOSITORY, and until kb/Work
*> PB365 the compiler tested the group: this program compiled with ZERO diagnostics, and the miss diagnostic
*> named the wrong condition out loud ("does not name a class of the compilation group").
*>
*> Rejected at 2002/2014/2023 — every edition at which Format 4 exists.  Below 2002 the FORMAT does not exist
*> and its introduction gate (COBOL0876, use-after-exception-object-2002) answers first with a different
*> code, which is why 85 is not listed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB365NOREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EO-SEC SECTION.
           USE AFTER EXCEPTION OBJECT CNR365.
       EO-P.
           DISPLAY "HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PB365NOREP.

       IDENTIFICATION DIVISION.
       CLASS-ID. CNR365.
       END CLASS CNR365.
*>--- test
*> id: pb365_use_eo_interface_two_pass
*> rules: [SR-14.9.49.3-16, SR-14.9.49.3-17, GR-14.9.49.4-1, GR-14.9.49.4-14, FMT-14.9.49.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.2 Format 4:  USE AFTER {EXCEPTION OBJECT | EO} {object-class-name-1 | interface-name-1}
      *> — a brace group requiring exactly one of TWO alternatives.  §2023:14.9.49.3 SR16 scopes the class arm and
      *> SR17 the interface arm: "Interface-name-1 shall be the name of an interface specified in the REPOSITORY
      *> paragraph."  §2023:14.9.49.4 GR14 selects among them in TWO PASSES:
      *>   a) "If object-class-name-1 is specified and the exception object that was raised is a factory object
      *>      or instance object of object-class-name-1 or of a subclass of object-class-name-1, the associated
      *>      declarative is executed and no other declaratives are executed; otherwise, all of the USE
      *>      statements in the source element are analyzed again and:"
      *>   b) "If interface-name-1 is specified and the exception object that was raised is described with an
      *>      IMPLEMENTS clause that references interface-name-1, the associated declarative is executed and no
      *>      other declaratives are executed".
      *> §2023:11.8.4 GR2 defines "implements" for an instance object as a CLOSURE — the direct IMPLEMENTS, plus
      *> anything an implemented interface inherits, plus anything an inherited class implements.
      *>
      *> THE POINT OF THIS PROGRAM IS THE PASS BOUNDARY, which a single interleaved scan cannot honour.  The
      *> INTERFACE declarative IF-SEC is written FIRST and CX and CY both IMPLEMENT IZ, so a one-pass
      *> source-order selector would run IF-SEC for BOTH raises.  GR14 runs every class entry first, so the
      *> raise of a CY runs CL-SEC even though IF-SEC is written earlier and also qualifies; only the raise of
      *> a CX — for which no class entry qualifies — reaches pass b).
      *>
      *> Before kb/Work PB365 this program did not compile at all: DeclBindUse resolved the Format-4 operand
      *> with the class table alone, so `USE AFTER EXCEPTION OBJECT IZ` was rejected COBOL0859 "does not
      *> name a class of the compilation group" — SR16's diagnostic answering SR17's question — and pass b)
      *> had no code at all.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  RAISE OY: §2023:14.9.29.4 GR1 makes OY the exception object; §2023:14.9.49.4 GR3 makes
      *> Format 4 selection replace the F1/F3 tiers; GR14 a) finds CL-SEC (OY is an instance object of CY) and
      *> "no other declaratives are executed" -> CLASS-CY.  A RAISE is not by itself fatal (§2023:14.9.29.4 GR2), so
      *> control returns after it -> AFTER-1.  RAISE OX: GR14 a) finds no qualifying class entry (CX is neither
      *> CY nor a subclass of it), the USE statements are analyzed again, and GR14 b) finds IF-SEC because CX's
      *> OBJECT paragraph is described with IMPLEMENTS IZ -> IFACE, then AFTER-2.  Expected, in order:
      *> CLASS-CY, AFTER-1, IFACE, AFTER-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB365F4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CX365
           CLASS CY365
           INTERFACE IZ365.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OX USAGE OBJECT REFERENCE CX365.
       01 OY USAGE OBJECT REFERENCE CY365.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IF-SEC SECTION.
           USE AFTER EXCEPTION OBJECT IZ365.
       IF-P.
           DISPLAY "IFACE".
       CL-SEC SECTION.
           USE AFTER EO CY365.
       CL-P.
           DISPLAY "CLASS-CY".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CY365 "NEW" RETURNING OY.
           RAISE OY.
           DISPLAY "AFTER-1".
           INVOKE CX365 "NEW" RETURNING OX.
           RAISE OX.
           DISPLAY "AFTER-2".
           GOBACK.
       END PROGRAM PB365F4.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IZ365.
       END INTERFACE IZ365.

       IDENTIFICATION DIVISION.
       CLASS-ID. CX365 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IZ365.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS IZ365.
       END OBJECT.
       END CLASS CX365.

       IDENTIFICATION DIVISION.
       CLASS-ID. CY365 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IZ365.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS IZ365.
       END OBJECT.
       END CLASS CY365.
*>--- test
*> id: l1-use-format1-names-sort-file
*> rules: [SR-14.9.49.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR2 — "File-name-1 or file-name-2 shall not be a sort or a merge file."
      *> This is the FILE-NAME-1 arm: a Format 1 USE (§2023:14.9.49.2 Format 1, whose operand brace
      *> holds "{ file-name-1 } …") names SRTF, which §2023:13.4.6 describes with a sort-merge file
      *> description entry (SD). SR2 is an ALL FORMATS rule, so every edition that has Format 1
      *> — 1985 onwards — shall reject it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE2A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "l1use2a-sort.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-REC.
          05 SRT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SRTF.
       BAD-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           SORT SRTF ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED.
           MOVE "AAA" TO SRT-KEY
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
               END-RETURN
           END-PERFORM.
*>--- test
*> id: l1-use-format3-names-sort-file
*> rules: [SR-14.9.49.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.49.3 SR2 — "File-name-1 or file-name-2 shall not be a sort or a merge file."
      *> This is the FILE-NAME-2 arm, the second half of the same rule: a Format 3 USE
      *> (§2023:14.9.49.2 Format 3 — "exception-name-2 { FILE file-name-2 } …") names SRTF, an SD
      *> file. SR13 is satisfied — EC-I-O begins with 'EC-I-O' — so the only rule this program
      *> breaks is SR2. Format 3 is the exception-condition model introduced with COBOL 2002,
      *> so 1985 is not a rejecting edition for THIS arm (it is covered by the file-name-1 arm
      *> in l1-use-format1-names-sort-file).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1USE2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRTF ASSIGN TO "l1use2b-sort.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SRTF.
       01 SRT-REC.
          05 SRT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BAD-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O FILE SRTF.
       BAD-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           SORT SRTF ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED.
           MOVE "AAA" TO SRT-KEY
           RELEASE SRT-REC.
       DRAIN.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SRTF RECORD
                   AT END MOVE "Y" TO EOF-FLAG
               END-RETURN
           END-PERFORM.
*>--- test
*> id: pb362-goto-into-declarative
*> rules: [SR-14.9.49.3-4]
*> portable: unverified
*>---
*> ISO §2023:14.9.49.3 SR4: "Procedure-names within a declarative section may be referenced in a different
*> declarative section or in a nondeclarative procedure only with a PERFORM statement." The GO TO DP1
*> in the nondeclarative portion names a paragraph of declarative section D1 (kb/Work PB362). The legal
*> PERFORM of the same paragraph is conformance:cases/14.9.49-USE/pb362_declaratives_reference_boundary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB362GID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb362gid.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           ADD 1 TO N.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1.
           GO TO DP1.
