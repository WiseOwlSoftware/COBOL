      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: da6-group-numeric-operand
      *> rules: [SR-14.9.2.3-2, SR-14.9.12.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1 - "An arithmetic expression may be an identifier referencing a NUMERIC data item, a
      *> numeric literal, the figurative constant ZERO ...". No group item is numeric (8.5.2.1), so G
      *> is not a permissible arithmetic operand. DA6: previously ACCEPTED, decoding the digits (R=000013 for
      *> a PIC X group) while a PIC 9-leaf group compiled and THREW at run time - the operand whose digits
      *> were unambiguous failed and the merely-textual one succeeded. --permissive still accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGDA6GROUPNUMERICO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2) VALUE "12".
       01 R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = G + 1.
           STOP RUN.
      *>--- test
      *> id: da6-refmod-numeric-operand
      *> rules: [SR-14.9.2.3-2, SR-14.9.12.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1 with 8.4.2.4 - a reference-modified slice is class ALPHANUMERIC, so it is not a numeric
      *> operand. The third shape of the same rule. --permissive accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGDA6REFMODNUMERIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0012".
       01 R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = X(1:2) + 1.
           STOP RUN.
      *>--- test
      *> id: pb128_resultant_categories
      *> rules: [SR-14.9.2.3-2, SR-14.9.8.3-1, SR-14.9.12.3-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB128 — the arithmetic resultant categories the syntax rules ADMIT, pinned from the legal
      *> side: DIVIDE's REMAINDER identifier-4 admits a NUMERIC-EDITED item (ISO 14.9.12.3 SR2 — the same
      *> rule that admits the GIVING quotient's editing), and ADD GIVING admits one (14.9.2.3 SR4). The
      *> negatives pb128-* pin the reject side (in-place receivers are numeric-only per SR2/SR1; alphanumeric
      *> receivers are nothing at all). Hand-derived: 10/3 -> Q=   3 R=1 edited as '   1'; 1+2 edited '  3'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128RC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(4) VALUE 10.
       01 Q PIC 9(4).
       01 RE PIC ZZZ9.
       01 GE PIC ZZ9.
       01  Q-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE D BY 3 GIVING Q REMAINDER RE
           MOVE Q TO Q-E
           DISPLAY "Q=" Q-E " R=" RE
           ADD 1 2 GIVING GE
           DISPLAY "G=" GE
           EXIT PROGRAM.
       END PROGRAM PB128RC.
      *>--- test
      *> id: pb155-add-string-literal
      *> rules: [SR-14.9.2.3-3, SR-14.9.12.3-3]
      *> portable: unverified
      *>---
      *> ISO 14.9.2.3 SR3 / 8.8.1.1: literals in arithmetic shall be
      *> NUMERIC literals; both formats of the alphanumeric literal are
      *> of class and category alphanumeric (8.3.3.2.1). This fell
      *> through to the numeric-literal path carrying its QUOTED text
      *> and died as a raw Roslyn error - the wrong stage (kb/Work
      *> PB155, the PB94 VALUE-clause fix's arithmetic sibling).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD "ABC" TO N
           STOP RUN.
      *>--- test
      *> id: pb236-add-giving-alphanumeric
      *> rules: [SR-14.9.2.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB236 row SR-14.9.2.3-4 - ISO 14.9.2.3 SR4: "Identifier-3 shall reference a numeric data item or a
      *> numeric-edited data item." X-ALPHA is category alphanumeric, so the GIVING resultant violates SR4.
      *> The row recorded this as decided by EMIT-time code (ArithmeticEmitter.StoreArith's default guard) - the
      *> program compiled clean and threw NotImplementedCobolFeatureException. The receiving-side category screen
      *> that closed it landed with kb/Work PB128 (commit d0a98f42, ExpressionBinder.ScreenResultant); this fixture
      *> is the WITNESS the row was missing, so the closure is pinned and not merely asserted. Its SR2 sibling
      *> (an in-place TO receiver, where numeric-edited is BARRED) is pb128-add-edited-in-place - the pair is what
      *> shows the editedOk axis is real and not a single blanket rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236ADDGIVX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ALPHA PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 2 GIVING X-ALPHA.
           STOP RUN.
      *>--- test
      *> id: pb236-add-giving-reference-modified
      *> rules: [SR-14.9.2.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB236 row SR-14.9.2.3-4, the arm that escaped even the run-time guard. ISO 8.4.3.3.4 GR6c makes a
      *> reference-modified result of a NUMERIC item class and category ALPHANUMERIC, so `N(1:2)` violates
      *> 14.9.2.3 SR4 - but the old guard read `target.Item.Pic` and PlaceDecorator.Item returns the INNER item, so
      *> the slice's category read back as Numeric and the guard PASSED. The store then handed a numeric value to
      *> PlaceRenderer's RefModPlace arm, which SPLICES A STRING: the failure was a raw Roslyn type error on
      *> generated user source, not even the named loud the record relied on.
      *> ScreenResultant (kb/Work PB128) tests the PLACE, not the decorated item, which is why the arm is now
      *> caught; this fixture pins that it stays caught, and the diagnostic quotes GR6c so the reason is the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236ADDGIVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 2 GIVING N(1:2).
           STOP RUN.
      *>--- test
      *> id: pb966-add-corr-level66-alias
      *> rules: [SR-14.9.2.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB966 - ADD CORRESPONDING REFUSES A LEVEL-66 OPERAND OF EITHER RENAMES FORM.
      *> 14.9.2.3 SR6: "Identifier-4 and identifier-5 shall be alphanumeric group items, national group
      *> items, variable-length groups, or strongly-typed group items and shall not be described with
      *> level-number 66." GALIAS renames the group SG WITHOUT the THROUGH phrase, so by 13.18.45.4 GR1
      *> it takes SG's attributes and storage - but it is still an entry described with level-number 66.
      *> The screen asked the item whose STORAGE the reference uses (SG) instead of the entry the NAME
      *> denotes (GALIAS), and this program compiled; the THROUGH form was already refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB966NAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 SG.
             10 A PIC 9(3) VALUE 1.
             10 B PIC 9(3) VALUE 2.
       66 GALIAS RENAMES SG.
       01 DST.
          05 A PIC 9(3) VALUE 10.
          05 B PIC 9(3) VALUE 20.
       PROCEDURE DIVISION.
           ADD CORRESPONDING GALIAS TO DST
           DISPLAY DST
           STOP RUN.
      *>--- test
      *> id: pb236-add-corr-elementary
      *> rules: [SR-14.9.2.3-6, SR-14.9.44.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB236 - ISO 14.9.2.3 SR6: "Identifier-4 and identifier-5 shall be alphanumeric group items,
      *> national group items, variable-length groups, or strongly-typed group items and shall not be described
      *> with level-number 66." ELEM is elementary, so the statement violates SR6 and 4.2.2 paragraph 2 puts the
      *> verdict in the COMPILE-TIME mechanism. Before PB236 the binder had the predicate AND the citation and
      *> still returned BoundUnsupported, so this program compiled clean and threw
      *> NotImplementedCobolFeatureException - telling the programmer THE COMPILER was incomplete when the SOURCE
      *> was wrong - and only if the statement was reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236CORRELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ELEM PIC 9(3) VALUE 5.
       01 GRP.
          05 A PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           ADD CORRESPONDING ELEM TO GRP.
           STOP RUN.
      *>--- test
      *> id: pb236-add-corr-level-66
      *> rules: [SR-14.9.2.3-6, SR-14.9.44.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB236 - ISO 14.9.2.3 SR6's SECOND clause: the operands "shall not be described with
      *> level-number 66". RN is a RENAMES entry. It was rejected before PB236 too, but INCIDENTALLY and for the
      *> WRONG REASON: DataBinder.BindRenames builds a 66 entry with no PICTURE and no children, so DataItem.IsGroup
      *> is false for it and it fell into the "elementary operand" arm. SR6 excludes it BY NAME, and the diagnostic
      *> now says so - a rejection for the rule the standard actually gives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236CORR66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 A PIC 9(3) VALUE 1.
          05 B PIC 9(3) VALUE 2.
       66 RN RENAMES A OF SRC THRU B.
       01 GRP.
          05 A PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           ADD CORRESPONDING RN TO GRP.
           STOP RUN.
