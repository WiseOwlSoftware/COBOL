*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: ec_storage_not_avail
*> rules: [GR-14.9.39.4-37, GR-14.9.39.4-38]
*> accept: [2023]
*> portable: unverified
*>---
      *> SET [SIZE OF] dynamic-length-item TO arithmetic-expression-5 (ISO §2023:14.9.39 Format 16, COBOL-2023): the
      *> nonfatal EC-STORAGE-NOT-AVAIL condition. GR37 — a value that does not evaluate to a nonnegative number sets
      *> the length to 0 and sets EC-STORAGE-NOT-AVAIL; the sign test is on the EVALUATED value, so a fractional
      *> negative in (-1,0) still triggers it (before the toward-zero truncation). GR38 — a value above the item's
      *> maximum size clamps to that maximum and sets EC-STORAGE-NOT-AVAIL. A within-range SET raises nothing (the
      *> negative control). All amounts here are data items (arithmetic-expression-5); the integer-2 literal form is
      *> compile-time bounded by SR34. Observed via FUNCTION EXCEPTION-STATUS (a 31-char left-justified name; 31
      *> spaces when no exception exists).
      >>TURN EC-STORAGE-NOT-AVAIL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-STORAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D    PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 WS-THREE PIC 9    VALUE 3.
       01 WS-FRAC PIC S9V9  VALUE -0.5.
       01 WS-NEG  PIC S9    VALUE -1.
       01 WS-BIG  PIC 99    VALUE 9.
       01 WS-N    PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-D.
      *> valid resize (5 -> 3): within range, raises nothing (the negative control).
           SET SIZE OF WS-D TO WS-THREE.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "OK LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR37 fractional negative (-0.5): the evaluated value is negative -> length 0 + EC-STORAGE-NOT-AVAIL.
           SET SIZE OF WS-D TO WS-FRAC.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "FRAC LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR37 integer negative (-1) -> length 0 + EC-STORAGE-NOT-AVAIL.
           SET SIZE OF WS-D TO WS-NEG.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "NEG LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
      *> GR38 above the LIMIT (9 > 5) -> clamp to 5 + EC-STORAGE-NOT-AVAIL.
           MOVE "XY" TO WS-D.
           SET SIZE OF WS-D TO WS-BIG.
           MOVE FUNCTION LENGTH(WS-D) TO WS-N.
           DISPLAY "CLAMP LEN=" WS-N " EC[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM EC-STORAGE.
*>--- test
*> id: pb463-set-size-below-2023
*> rules: [GR-14.9.39.4-38]
*> portable: unverified
*>---
      *> SET [SIZE OF] data-name-3 TO ... (ISO 14.9.39 Format 16) is a COBOL-2023 introduction: the DYNAMIC
      *> LENGTH clause the item is declared with arrived in COBOL-2014 (8.5.1.10 / 13.18.19), but the SET format
      *> that changes an item's current length did not. Below 2023 the statement is refused with the edition-band
      *> COBOL0900 - the maximum-size rules 14.9.39.4 GR37-GR39 apply to (8.5.1.10.1, docs/CONFORMANCE.md
      *> section 7 row DOC-A.1-62) have no statement to govern there. kb/Work PB463.
      *> The declaration itself is legal at 2014, so this fixture isolates the SET format: at 85 and 2002 the
      *> DYNAMIC LENGTH clause takes the same code, which is why all three editions are named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB463N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-D
           SET SIZE OF WS-D TO 12
           DISPLAY WS-D
           STOP RUN.
*>--- test
*> id: pb461-level88-all-literal-zero-length
*> rules: [GR-14.9.39.4-6]
*> portable: unverified
*>---
      *> ISO 8.3.3.6.3 SR2: literal-1 of the figurative ALL literal-1 "shall be neither a figurative constant nor
      *> a zero-length literal". kb/Work PB461: the sibling arm of pb71-all-literal-zero-length, which pins the
      *> MOVE sender. The level-88 VALUE operand is now parted by the SAME one classifier
      *> (FigurativeConstants.Classify) as every other reader of the form, so the arm that recognizes Format 6
      *> and the arm that refuses an illegal literal-1 have to stay in agreement HERE too: recognizing the form
      *> is not accepting it. Rejected at every edition - SR2 has no edition gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB461NZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AR PIC X(4) VALUE "ZZZZ".
          88 AR-EMPTY VALUE ALL "".
       PROCEDURE DIVISION.
           SET AR-EMPTY TO TRUE.
           STOP RUN.
*>--- test
*> id: pb461_all_literal_value_categories
*> rules: [GR-14.9.39.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB461 - the SAME level-88 round trip as conformance-suite/cases/14.9.39-SET/pb461_all_literal_value_roundtrip_85,
      *> over the categories COBOL-2002 introduced. ISO 8.3.3.6.3 SR2 admits an alphanumeric, boolean OR national
      *> literal-1 in Format 6, so the ALL-literal rule has to reach all three; 8.3.3.6.4 GR2 sizes each in the
      *> conditional variable's OWN positions (national positions for a PIC N item, boolean positions for a PIC 1
      *> item), and 14.9.39.4 GR6 stores it "according to the rules for the VALUE clause" so that 8.8.4.5.3 GR3
      *> then reads it back true. The expected images are GR2's repeat-then-truncate: ALL N"AB" on N(4) is ABAB,
      *> ALL N"AB" on N(5) is ABABA, ALL B"10" on 1(4) is 1010, ALL B"10" on 1(5) is 10101.
      *>
      *> MEASURED BEFORE the fix: the SET emitter had no Format-6 arm at all, so a national conditional variable
      *> took the glued parse text and printed ALLN, and its own condition was false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB461-ALL-VALUE-CAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC N(4) VALUE N"ZZZZ".
          88 A-AB VALUE ALL N"AB".
       01 WS-B PIC N(5) VALUE N"ZZZZZ".
          88 B-AB VALUE ALL N"AB".
       01 WS-C PIC 1(4) VALUE B"1111".
          88 C-10 VALUE ALL B"10".
       01 WS-D PIC 1(5) VALUE B"11111".
          88 D-10 VALUE ALL B"10".
       01 WS-E PIC N(4) VALUE N"ZZZZ".
          88 E-SP VALUE ALL SPACES.
       PROCEDURE DIVISION.
           SET A-AB TO TRUE
           DISPLAY "A=[" WS-A "]"
           IF A-AB DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-AB TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-AB DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-10 TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-10 DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           SET D-10 TO TRUE
           DISPLAY "D=[" WS-D "]"
           IF D-10 DISPLAY "D-TRUE" ELSE DISPLAY "D-FALSE" END-IF
           SET E-SP TO TRUE
           DISPLAY "E=[" WS-E "]"
           IF E-SP DISPLAY "E-TRUE" ELSE DISPLAY "E-FALSE" END-IF
           GOBACK.
END PROGRAM PB461-ALL-VALUE-CAT.
*>--- test
*> id: pb450-set-false-in-second-group-below-2002
*> rules: [GR-14.9.39.4-8]
*> portable: unverified
*>---
*> kb/Work PB450 - the COBOL-2002 introduction gate on SET condition-name TO FALSE, asked at the position a
*> STATEMENT-level gate cannot see. ISO 14.9.39.2 Format 4 repeats the whole
*> `{ condition-name-1 } ... TO { TRUE | FALSE }` unit, so the FALSE arm here is written in the SECOND group
*> and the first group is a plain COBOL-85 TRUE. The gate reads every group's own keyword
*> (VersionConformancePass.ParseArm.VisitSetBooleanStatement over setConditionPhrase), so it fires; a gate
*> that asked the statement node for its FALSE token after the phrase rule landed would find none and let a
*> COBOL-2002 construct through unmeasured at --std 85.
*> The FALSE arm's COBOL-2002 date is constructs.json set-condition-false-2002 - "COBOL-85's Format 4 has the
*> TRUE arm only" - on the same derived authority as its VALUE-clause half (value-false-phrase-2002); the
*> 2023 Annex E carries no 85->2002 SET row (the A1 authority-sufficiency gap D18).
*> 85 ONLY: at 2002 and above this is conforming source and is the positive
*> conformance-suite/cases/14.9.39-SET/pb450_set_condition_mixed_groups.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB450G2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-P PIC X VALUE "N".
   88 P-YES VALUE "Y".
01 WS-Q PIC X VALUE "N".
   88 Q-YES VALUE "Y" WHEN SET TO FALSE "N".
PROCEDURE DIVISION.
MAIN-P.
    SET P-YES TO TRUE Q-YES TO FALSE.
    DISPLAY WS-P WS-Q.
    STOP RUN.
*>--- test
*> id: pb450_set_condition_mixed_groups
*> rules: [GR-14.9.39.4-8, FMT-14.9.39.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! THE GROUPS OF ONE FORMAT-4 STATEMENT NEED NOT AGREE. kb/Work PB450.
      *>
      *> ISO 14.9.39.2 Format 4 repeats the WHOLE `{ condition-name-1 } ... TO { TRUE | FALSE }` unit
      *> ("The outer braces enclose the single repeated unit; the trailing `...` repeats the whole braced
      *> portion"), so the TRUE/FALSE choice belongs to each GROUP and not to the statement. A binder that
      *> read the keyword once per statement would store the first group's arm into every group.
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   14.9.39.4 GR8 - "If multiple condition-names are specified, the results are the same as if a
      *>   separate SET statement had been written for each condition-name-1" - so each group acts in
      *>   WRITTEN ORDER and a later group may overwrite an earlier one's conditional variable.
      *>   GR6 places "the literal in the VALUE clause" (13.18.63.4 GR20's FIRST literal) for a TRUE group;
      *>   GR7 places "the literal in the FALSE phrase of the VALUE clause" for a FALSE group, both
      *>   "according to the rules for the VALUE clause".
      *>     SET P-YES TO TRUE Q-YES TO FALSE   -> WS-P = "Y", WS-Q = "N"
      *>     SET P-YES TO FALSE Q-YES TO TRUE P-YES TO TRUE
      *>                                        -> group 1 stores "N" into WS-P, group 2 stores "Y" into
      *>                                           WS-Q, group 3 stores "Y" back into WS-P: WS-P = "Y".
      *>   8.8.4.5.3 GR2 then decides each IF against the value the store left.
      *>
      *> The FALSE arm is a COBOL-2002 addition (constructs.json set-condition-false-2002 /
      *> value-false-phrase-2002), which is why the mixed form lives here and its TRUE-only twin in the 85
      *> corpus (85/pb450_set_outer_repetition). negative/pb450-set-false-in-second-group-below-2002 pins
      *> the edge below this one, and pins it on the SECOND group - the position a statement-level gate
      *> could not see.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450MIXGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC X VALUE "N".
          88 P-YES VALUE "Y" WHEN SET TO FALSE "N".
       01 WS-Q PIC X VALUE "N".
          88 Q-YES VALUE "Y" WHEN SET TO FALSE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SET P-YES TO TRUE Q-YES TO FALSE
           DISPLAY "P=" WS-P " Q=" WS-Q
           IF P-YES DISPLAY "P-ON=yes" ELSE DISPLAY "P-ON=no" END-IF
           IF Q-YES DISPLAY "Q-ON=yes" ELSE DISPLAY "Q-ON=no" END-IF
           SET P-YES TO FALSE Q-YES TO TRUE P-YES TO TRUE
           DISPLAY "P2=" WS-P " Q2=" WS-Q
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB450MIXGRP.
*>--- test
*> id: oo_universal
*> rules: [GR-14.9.39.4-9]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOUV3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CUV1A
           CLASS CUV1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 A USAGE OBJECT REFERENCE CUV1A.
       01 B USAGE OBJECT REFERENCE CUV1B.
       01 N PIC 9(4) VALUE 5.
       01 R PIC 9(4).
       01 MNAME PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CUV1A "NEW" RETURNING A.
           INVOKE CUV1B "NEW" RETURNING B.
           SET U TO A.
           INVOKE U "DESCRIBE".
           SET U TO B.
           INVOKE U "DESCRIBE".
           SET U TO NULL.
           MOVE "BUMP" TO MNAME.
           SET U TO A.
           INVOKE U MNAME USING N RETURNING R.
           DISPLAY "R=" R " N=" N.
           GOBACK.
       END PROGRAM OOUV3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CUV1A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DESCRIBE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "I-AM-A".
       END METHOD DESCRIBE.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-N RETURNING LK-R.
       MAIN.
           ADD 1 TO LK-N.
           COMPUTE LK-R = LK-N * 2.
       END METHOD BUMP.
       END OBJECT.
       END CLASS CUV1A.

       IDENTIFICATION DIVISION.
       CLASS-ID. CUV1B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DESCRIBE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "I-AM-B".
       END METHOD DESCRIBE.
       END OBJECT.
       END CLASS CUV1B.
*>--- test
*> id: pb212-set-receiver-noninteger
*> rules: [SR-14.9.39.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR1: "Identifier-1 shall reference a data item of
      *> class index or an integer data item." PIC 9(4)V99 is neither; it
      *> used to store the occurrence number as 000200.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 R PIC 9(4)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2.
           SET R TO IX.
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: oo-set-self-interface-not-implemented
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
*> ISO §2023:14.9.39.3 SR10d.2: when the receiver of a SET … TO SELF is described with an interface-name that
*> identifies int-1, and the SET statement is contained in a method within the INSTANCE definition of the
*> class, "that instance definition shall be described with an IMPLEMENTS clause that references int-1".
*> CSELFN's OBJECT implements nothing, so SET R TO SELF — with R described as OBJECT REFERENCE ISELFN —
*> violates SR10d2 and shall be rejected at bind.
*> Before this check the binder looked the receiver's type up with a CLASS-only Find, so an interface-typed
*> receiver matched neither arm and the statement bound clean; the emitter then rendered a raw (ISELFN)(this)
*> cast, which is an InvalidCastException at run time and — for a sealed class — a Roslyn CS error on
*> generated user source, which the no-CS-on-user-source rule forbids.
IDENTIFICATION DIVISION.
PROGRAM-ID. OOSELFN1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS CSELFN
    INTERFACE ISELFN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C USAGE OBJECT REFERENCE CSELFN.
PROCEDURE DIVISION.
MAIN.
    INVOKE CSELFN "NEW" RETURNING C.
    INVOKE C "GRAB".
    STOP RUN.
END PROGRAM OOSELFN1.

IDENTIFICATION DIVISION.
INTERFACE-ID. ISELFN.
PROCEDURE DIVISION.
METHOD-ID. PING.
PROCEDURE DIVISION.
END METHOD PING.
END INTERFACE ISELFN.

IDENTIFICATION DIVISION.
CLASS-ID. CSELFN INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ISELFN.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE ISELFN.
PROCEDURE DIVISION.
METHOD-ID. GRAB.
PROCEDURE DIVISION.
MAIN.
    SET R TO SELF.
END METHOD GRAB.
END OBJECT.
END CLASS CSELFN.
*>--- test
*> id: oo_set_self_interface
*> rules: [SR-14.9.39.3-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 SR10d.2: SET … TO SELF into a receiver described with an interface-name is legal
      *> exactly when the INSTANCE definition containing the SET "is described with an IMPLEMENTS clause that
      *> references int-1". CSELFY's OBJECT does IMPLEMENT ISELFY, so the SET conforms and SELF widens to the
      *> interface view. The positive control for the SR10d2 rejection in
      *> negative/oo-set-self-interface-not-implemented — the two differ only by the IMPLEMENTS clause, which
      *> is what makes this pair a test of the RULE rather than of the program.
      *> The interface view is then INVOKEd back through, so the widening is proved to reach a working
      *> receiver rather than merely to bind: expected output is PONG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOSELFY1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CSELFY
           INTERFACE ISELFY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE CSELFY.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CSELFY "NEW" RETURNING C.
           INVOKE C "GRAB".
           GOBACK.
       END PROGRAM OOSELFY1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISELFY.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE ISELFY.

       IDENTIFICATION DIVISION.
       CLASS-ID. CSELFY INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE ISELFY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS ISELFY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE ISELFY.
       PROCEDURE DIVISION.
       METHOD-ID. GRAB.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
           INVOKE R "PING".
       END METHOD GRAB.

       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PONG".
       END METHOD PING.
       END OBJECT.
       END CLASS CSELFY.
*>--- test
*> id: pb451-self-sender-factory-not-implements
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 d)1.: with a SELF sender and identifier-3 described
      *> with an interface-name that identifies int-1, "if the SET statement is contained in a
      *> method within the factory definition of the class, that factory definition shall be
      *> described with an IMPLEMENTS clause that references int-1."
      *> The FACTORY / INSTANCE axis is the load-bearing one and this fixture isolates it: the
      *> INSTANCE definition DOES implement the interface and the FACTORY definition does not,
      *> so a screen keyed on the wrong definition — or on the class as a whole — accepts the
      *> program.  d)2., the instance twin, is pinned by conformance:cases/14.9.39-SET/oo_set_self_interface
      *> and conformance:cases/14.9.39-SET/oo-set-self-interface-not-implemented; d)1. had no shipped
      *> witness before this one.  The relation is §2023:11.4.4 GR2's — direct IMPLEMENTS, an
      *> implemented interface that INHERITS int-1, or an inherited class whose factory object
      *> implements it — and all three legs are exercised positively by
      *> conformance:cases/11.4-FACTORY/pb451_set_format5_self_sender; none of them holds here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N9C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N9C "MK".
           STOP RUN.
       END PROGRAM PB451N9.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB451N9I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB451N9I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N9C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N9I.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N9I.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB451N9I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451N9C.
*>--- test
*> id: pb929-set-sr10-active-class-sender-not-implementing
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 c) 2.: for an interface-name receiver, a sender described with an ACTIVE-CLASS
      *> phrase and WITHOUT a FACTORY phrase is permitted only if "the objects of the class containing the data item
      *> referenced by identifier-4 shall implement int-1".  A is described ACTIVE-CLASS inside method MK of the
      *> instance definition of P9C2C; that instance definition carries no IMPLEMENTS clause (it only names P9C2I in
      *> the REPOSITORY), so SET IR TO A (IR described with the interface P9C2I) violates SR10 c) 2. and shall be refused.
      *> The conforming twin is conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor (SET IR TO A
      *> inside method MK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9C2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OY USAGE OBJECT REFERENCE P9C2C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P9C2C "NEW" RETURNING OY.
           INVOKE OY "MK".
           STOP RUN.
       END PROGRAM P9C2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9C2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9C2I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9C2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9C2I.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 IR USAGE OBJECT REFERENCE P9C2I.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET IR TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS P9C2C.
