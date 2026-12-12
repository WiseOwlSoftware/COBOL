*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb412-go-to-depending-without-names
*> rules: [FMT-14.9.17.2]
*> portable: unverified
*>---
*> kb/Work PB412 — A DEPENDING PHRASE WITH NO PROCEDURE-NAME. §2023:14.9.17.2 Format 2 prints
*> `GO TO { procedure-name-1 } … DEPENDING ON identifier-1`; 5.2.6.3 requires one alternative of a brace group
*> to be explicitly specified, so at least one procedure-name is obligatory, and Format 1 has no DEPENDING
*> phrase at all. No format admits this program at any of 1985/2002/2014/2023.
*> WHAT THIS WITNESS PINS: until this fix the program COMPILED CLEAN and the compiler emitted a loud stage, so
*> the run unit died with `NotImplementedCobolFeatureException: … GO TO DEPENDING without procedure-names` —
*> telling the user a FEATURE was unimplemented when the truth was that the source is illegal, and deferring to
*> RUN TIME a defect the compiler had in hand at parse time.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB412NEG2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "START".
    GO TO DEPENDING ON W-N.
    STOP RUN.
*>--- test
*> id: pb412-go-to-names-without-depending
*> rules: [FMT-14.9.17.2]
*> portable: unverified
*>---
*> kb/Work PB412 — MORE THAN ONE PROCEDURE-NAME AND NO DEPENDING PHRASE. §2023:14.9.17.2 prints exactly two general
*> formats (canonical PDF page 660 / printed folio 630, rendered at 190 dpi because the diagram is
*> load-bearing): Format 1 is `GO TO procedure-name-1` — ONE procedure-name, UNBRACKETED, and no DEPENDING —
*> and Format 2 is `GO TO { procedure-name-1 } … DEPENDING ON identifier-1`, whose DEPENDING is underlined and
*> therefore required (5.2.2). 5.2.6.2 gives the omission licence to BRACKETED portions only, so neither format
*> admits this program. Neither format changed shape across 1985/2002/2014/2023, so it is refused at all four.
*> WHAT THIS WITNESS PINS: until this fix `goToStatement` was the single union
*> `GO TO? procedureName? (procedureName)* (DEPENDING ON? dataReference)?`, this program COMPILED CLEAN at every
*> edition, and the binder's Format-1 arm read names[0] and DISCARDED PARA-B without a word — a program that
*> means nothing under the standard was given a specific behaviour instead of a diagnostic.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB412NEG1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "START".
    GO TO PARA-A PARA-B.
PARA-A.
    DISPLAY "A".
    STOP RUN.
PARA-B.
    DISPLAY "B".
    STOP RUN.
*>--- test
*> id: pb395-turn-data-incompatible-below-2002
*> rules: [GR-14.9.17.4-2]
*> portable: unverified
*>---
      *> The edition gate under conformance:cases/14.9.17-GO-TO/pb395_goto_depending_incompatible. §2023:14.9.17.4 GR2's
      *> EC-DATA-INCOMPATIBLE sentence is only OBSERVABLE where checking can be enabled, and the §2023:7.3
      *> compiler-directive facility — >>TURN (§2023:7.3.25) — is a COBOL-2002 introduction, so the same program is
      *> refused at 1985. The transfer and fall-through halves of GR2 are edition-independent and are exercised by
      *> the positive golden; this fixture exists so the 2002 floor of the EC half cannot drift unnoticed.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB395TURNGATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SEL PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P-A DEPENDING ON SEL.
           STOP RUN.
       P-A.
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb395_goto_depending_incompatible
*> rules: [GR-14.9.17.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.17.4 GR2 (GO TO, Format 2), whole: "If the value of identifier-1 is 1, 2, …, or n, control is
      *> transferred to the first statement of the procedure named by procedure-name-1, procedure-name-2, …, or
      *> procedure-name-n, respectively. If the content of identifier-1 is not numeric, the EC-DATA-INCOMPATIBLE
      *> exception condition is set to exist. If the value of identifier-1 is anything other than the positive or
      *> unsigned integers 1 through n, no transfer occurs and control passes to the next statement."
      *> All three halves are measured here, in that order.
      *>
      *> The condition is the §2023:14.6.13.2 GR2 sibling — "When the content of a numeric sending item … is
      *> referenced during the execution of a statement and the content of that sending operand would evaluate to
      *> false in a numeric class condition, the result of the reference is undefined and an EC-DATA-INCOMPATIBLE
      *> exception condition is set to exist" — reached here through a REDEFINES window holding "AB". Table 13
      *> makes it FATAL, so the declarative's RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2) is what keeps the run unit
      *> alive past it; GR2 leaves the RESULT of the reference undefined, so nothing here displays a selected
      *> paragraph — only that the condition was raised and that control resumed at the statement after the GO TO.
      *>
      *> 2002 is the introducing edition of the OBSERVABLE: the §2023:7.3 compiler-directive facility (>>TURN) and the
      *> exception-condition declaratives are COBOL-2002 introductions, so the EC half cannot be written at 85 —
      *> see conformance:cases/14.9.17-GO-TO/pb395-turn-data-incompatible-below-2002. The transfer and fall-through halves
      *> are edition-independent.
      *>
      *> kb/Work PB395 / PB230: EC-DATA-INCOMPATIBLE used to be armed by a STATEMENT-KIND test (`node is
      *> BoundMove`) where the clause hangs it on a SENDING-OPERAND reference, so GO TO … DEPENDING read the
      *> incompatible item in silence. No golden covered the §2023:14.6.13.2 leg for any verb; this is that golden.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB395GOTODEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 W-X PIC X(2) VALUE "AB".
       01 R REDEFINES G.
          05 W-N PIC 9(2).
       01 SEL PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           GO TO P-A P-B DEPENDING ON SEL.
           DISPLAY "NOT-REACHED".
       P-A.
           DISPLAY "A".
           GO TO P-OUT.
       P-B.
           DISPLAY "B".
       P-OUT.
           MOVE 0 TO SEL.
           GO TO P-A2 P-B2 DEPENDING ON SEL
           DISPLAY "FELL-THROUGH"
           GO TO P-INCOMPAT.
       P-A2.
           DISPLAY "A2".
           GO TO P-INCOMPAT.
       P-B2.
           DISPLAY "B2".
       P-INCOMPAT.
           DISPLAY "SEL=[" W-X "]"
           GO TO P-A3 P-B3 DEPENDING ON W-N
           DISPLAY "AFTER-RESUME"
           GOBACK.
       P-A3.
           DISPLAY "A3".
           GOBACK.
       P-B3.
           DISPLAY "B3".
           GOBACK.
END PROGRAM PB395GOTODEP.
*>--- test
*> id: pb210-go-to-depending-noninteger
*> rules: [SR-14.9.17.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.17.3 SR1: "Identifier-1 shall reference a numeric
      *> elementary data item that is an integer." PIC 9V9 is not an integer;
      *> it used to be truncated (2.7 -> 2) and select the second name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB210N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 SEL PIC 9V9 VALUE 2.7.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO MAIN-P MAIN-P DEPENDING ON SEL.
           DISPLAY "FELL".
           STOP RUN.
*>--- test
*> id: pb397-go-to-not-last
*> rules: [SR-14.9.17.3-2]
*> portable: unverified
*>---
*> kb/Work PB397 - ISO/IEC 1989:2023 14.9.17.3 SR2: "If a GO TO statement represented by format 1 appears in a
*> consecutive sequence of imperative statements within a sentence, it shall appear as the last statement in that
*> sequence." No edition qualifier, so all four editions refuse. The sentence below has three statements and the
*> GO TO is the second; the DISPLAY after it can never execute, which is the symptom the rule exists to prevent
*> (a missing period) and which produced no diagnostic of any severity before the rule was asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"  GO TO PARA-A  DISPLAY "AFTER-GO-TO".
       PARA-A.
           DISPLAY "A-TAKEN".
           STOP RUN.
