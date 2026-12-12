*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: udf_bare_zero_arg
*> rules: [GR-14.9.18.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work R35 - 8.4.3.2.3 SR2 permits omitting the word FUNCTION for a REPOSITORY-declared
      *> USER function exactly as for a declared intrinsic, and a zero-argument function's reference
      *> is then a BARE NAME. PB7 fixed the intrinsic arm of the bare-name form; the UDF arm was
      *> never asked (the two-arm-dispatch shape a sixth time), so MOVE WITHOUTPAR TO X fell to the
      *> data path - compile-clean + runtime death before R30, "undefined" after. The differential's
      *> run_functions:4457 (GnuCOBOL's own testsuite) found it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. R35FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R-OUT PIC 9(4).
       PROCEDURE DIVISION RETURNING R-OUT.
           MOVE 42 TO R-OUT.
           GOBACK.
       END FUNCTION R35FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. R35BARE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION R35FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           MOVE R35FN TO X.
           DISPLAY X.
           STOP RUN.
*>--- test
*> id: pb409-goback-in-global-declarative
*> rules: [SR-14.9.18.3-1]
*> portable: unverified
*>---
      *> kb/Work PB409. ISO 14.9.18.3 SR1: "The GOBACK statement shall not be specified in a declarative
      *> procedure for which the GLOBAL phrase is specified in the associated USE statement." Every edition
      *> that has the GOBACK statement at all (a 2002 introduction) states this rule, and 4.2.2 obliges a
      *> conforming implementation to indicate a syntax-rule violation at compile time - a silent accept is
      *> not one. The USE statement here is 1985-legal, so the ONLY rule this program breaks above 85 is SR1.
      *> POSITIVE CONTROL: the same declarative without the GLOBAL phrase is accepted -
      *> ExitPlacementContextDriftTests.ReturnStatementInADeclarative_FollowsTheGlobalPhrase row PBGD01.
      *> NOT THIS RULE: a GOBACK written OUTSIDE the declarative but executed within its RANGE is LEGAL and
      *> is governed at run time by 14.9.18.4 GR6 (EC-FLOW-GLOBAL-GOBACK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB409.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "negpb409.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-PARA.
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb6175-goback-global-declarative-cites-2014
*> rules: [SR-14.9.18.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6175 - COBOL 2014 states the GOBACK rule as its own 14.9.17.2 SR1: "The GOBACK statement shall not be
      *> specified in a declarative procedure for which the GLOBAL phrase is specified in the associated USE statement."
      *> The program breaks only that rule (the USE statement is legal at every edition), so at --std 2014 the refusal
      *> (COBOL2102) cites §2014:14.9.17.2 SR1, the rule of the edition compiled at, not §2023:14.9.18.3 SR1.
      *> pb409-goback-in-global-declarative is the same refusal at 2002, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6175G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb6175g.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-PARA.
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb4722-goback-raising-ecuser-not-in-pd-position
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.18.3 SR2 - an EC-USER exception-name shall be specified in the RAISING phrase of the
      *> procedure division header. The refusal (COBOL0717) is reported at the exception-name word
      *> (kb/Work PB4722), not at the GOBACK keyword. The statement is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING EXCEPTION EC-USER-FOO.
*>--- test
*> id: pb4722-goback-raising-exception-name-position
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.18.3 SR2 - GOBACK RAISING EXCEPTION names a level-3 exception-name; the refusal
      *> (COBOL0711) is reported at the exception-name word (kb/Work PB4722), not at the GOBACK keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING EXCEPTION EC-BOGUS.
*>--- test
*> id: pb4722-goback-raising-non-object-position
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.18.3 SR4 - GOBACK RAISING identifier-1 shall be an object reference; the refusal
      *> (COBOL4211) is reported at identifier-1 (kb/Work PB4722), not at the GOBACK keyword.
      *> The statement below is at line 17, its keyword at column 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING X.
*>--- test
*> id: pb4722-goback-raising-null-position
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.18.3 SR4 - identifier-1 shall be an object reference; NULL references no object, so the
      *> refusal (COBOL4211) is reported at the word NULL (kb/Work PB4722), not at the GOBACK keyword.
      *> The word sits at (line 17, column 27) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING NULL.
*>--- test
*> id: pb5716-goback-raising-active-class-factory
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
*> NEGATIVE (kb/Work PB5716). §2023:14.9.18.3 SR4c: when identifier-1 is described
*> with ACTIVE-CLASS, "the presence or absence of the FACTORY phrase is the same"
*> in its description as in the RAISING phrase of the procedure division header.
*> X has no FACTORY phrase and the header says RAISING FACTORY OF XAC5716, so the
*> statement is refused (COBOL4211). COBOL-2002's c) has no FACTORY agreement and
*> accepts the same source: g2-exit-raising-active-class-factory.
IDENTIFICATION DIVISION.
CLASS-ID. XAC5716 INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RAISING FACTORY OF XAC5716.
P1.
    SET X TO SELF.
    GOBACK RAISING X.
END METHOD M1.
END OBJECT.
END CLASS XAC5716.
*>--- test
*> id: pb815-raising-factory-presence-mismatch
*> rules: [SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> kb/Work PB815 -- ISO 14.9.18.3 SR4 a): "the presence or absence of the FACTORY phrase is the same in
      *> the data description entry of identifier-1 as in the RAISING phrase of the procedure division header
      *> of the containing source element".  The header lists CN815A WITHOUT the FACTORY phrase; identifier-1
      *> is described FACTORY OF CN815A.  The class matches, the FACTORY axis does not -> COBOL4211 (SR4a).
      *> Before PB815 this axis could not be written on the header end at all (RAISING cobolWord+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PN815A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CN815A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF CN815A.
       PROCEDURE DIVISION RAISING CN815A.
       MAIN-P.
           SET F TO CN815A.
           GOBACK RAISING F.
       END PROGRAM PN815A.

       IDENTIFICATION DIVISION.
       CLASS-ID. CN815A.
       END CLASS CN815A.
*>--- test
*> id: pb410-goback-raising-last-out-of-place
*> rules: [SR-14.9.18.3-5]
*> portable: unverified
*>---
      *> kb/Work PB410. ISO 14.9.18.3 SR5: "The LAST phrase may be specified only in a declarative procedure
      *> or WHEN phrase of a PERFORM statement." MAIN-PARA is neither, so this program is in error at every
      *> edition that has the RAISING phrase (a 2002 introduction), and 4.2.2 obliges a compile-time
      *> indication. The rule carries NO method qualifier - the same statement inside a method's PERFORM WHEN
      *> is LEGAL, which is the half the compiler used to refuse.
      *> POSITIVE CONTROLS: the declarative position -
      *> ExitPlacementContextDriftTests.RaisingLastInADeclarative_IsAccepted; the WHEN-phrase position, on
      *> BOTH arms of the 14.9.18.4 GR2/GR4 fork -
      *> GobackStatusArmParityTests.RaisingLastInAPerformWhenPhrase_IsAcceptedOnBothArms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB410.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           GOBACK RAISING LAST EXCEPTION.
*>--- test
*> id: pb411_goback_status_operand_and_method_arm
*> rules: [SR-14.9.18.3-6]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB411 — THE TERMINATION-STATUS OPERAND, at the edition that introduced it on GOBACK.
      *>
      *> Two rules, one screen, and the golden exists because BOTH were wrong and in OPPOSITE directions.
      *>
      *> LEG 1 — an ALPHANUMERIC GROUP is a legal status operand. ISO 14.9.18.3 syntax rule 6 (and its
      *> word-for-word twin 14.9.42.3 syntax rule 2 for STOP RUN): "Identifier-2 shall reference an integer data
      *> item or a data item with usage display or usage national." 8.5.2.1: "An alphanumeric group item is
      *> treated as though it had a usage of display." The group therefore SATISFIES the second alternative.
      *> Before the fix both verbs rejected it with COBOL1704 - a diagnostic quoting the very rule the operand
      *> meets - because the screen asked the item's elementary PICTURE, which a group has none of, and read that
      *> absence as "no usage at all".
      *>
      *> LEG 2 — the METHOD arm owes the same rules. 14.9.18.3's syntax rules carry no context qualifier at all;
      *> only General rules 7, 8, 9 and 10 do, and each of those opens "If the GOBACK ... is executing in a main
      *> program". So a method's GOBACK owes SR6/SR7/SR8 (and the COBOL-2023 introduction gate) in full, and
      *> carries no operating-system indication at all - a method is never a main program. Before the fix the
      *> method arm of the bind read only the RETURNING and RAISING phrases and dropped the status phrase in
      *> silence, so neither the syntax rules nor the edition gate ever ran there.
      *>
      *> WHAT THE OUTPUT PROVES. "IN-METHOD" and "AFTER-INVOKE" prove the method's GOBACK ... WITH ERROR STATUS
      *> compiled (SR6 admits the group) and returned to the INVOKE. The run unit then ends through its own
      *> STOP RUN, so the method's ERROR status is INERT exactly as GR7-GR10 require: the DISPLAY after the
      *> INVOKE is reached, and nothing about the method return indicates an error termination.
      *>
      *> The exit-code half of the rule (14.9.18.4 GR10 / 14.9.42.4 GR5, docs/CONFORMANCE.md item 192's published
      *> determination) is asserted where a golden cannot reach - StopGobackExitCodeTests, which runs the program
      *> and reads its status - because a corpus golden compares stdout only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB411GSO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB411.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CB411.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CB411 "NEW" RETURNING O.
           INVOKE O "PING".
           DISPLAY "AFTER-INVOKE".
           STOP RUN.
       END PROGRAM PB411GSO.

       IDENTIFICATION DIVISION.
       CLASS-ID. CB411 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STATUS-GRP.
          05 WS-SG-A PIC X VALUE "4".
          05 WS-SG-B PIC X VALUE "1".
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "IN-METHOD".
           GOBACK WITH ERROR STATUS WS-STATUS-GRP.
       END METHOD PING.
       END OBJECT.
       END CLASS CB411.
*>--- test
*> id: pb411-status-strongly-typed-group
*> rules: [SR-14.9.18.3-6, SR-14.9.42.3-2]
*> portable: unverified
*>---
      *> kb/Work PB411 — THE EDGE OF 8.5.2.1's GROUP SENTENCE, and the reason the
      *> fix is not "any group is usage display".
      *> 14.9.42.3 syntax rule 2 (and its twin 14.9.18.3 SR6): "Identifier-1 shall
      *> reference an integer data item or a data item with usage display or usage
      *> national." 8.5.2.1 supplies the group answer - "An alphanumeric group item
      *> is treated as though it had a usage of display" - and 3.11 defines that
      *> term BY EXCLUSION: "group item except for a bit group item, a national
      *> group item, a strongly-typed group item, or a variable-length group item".
      *> A strongly-typed group is therefore NOT reached by that sentence; 8.5.2.1
      *> gives it its type-name as class and category and states no usage for it at
      *> all, so it meets neither alternative of SR2 and is in error here.
      *> This fixture REPLACES pb169-status-group-identifier, which pinned the
      *> rejection of a PLAIN alphanumeric group - legal source that this compiler
      *> refused for three editions while a green test held the refusal in place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB411STG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TD IS TYPEDEF STRONG.
          05 WS-TD-A PIC X(2).
       01 WS-STRONG TYPE WS-TD.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN WITH ERROR STATUS WS-STRONG.
