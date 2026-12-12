*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb415-initialize-category-national-85
*> rules: [FMT-14.9.20.2]
*> portable: unverified
*>---
*> kb/Work PB415 — the EDITION EDGE of the INITIALIZE category-name list. ISO 14.9.20.2 prints thirteen
*> category names; five are COBOL-85 words and eight entered later with the data categories they name.
*> ISO 8.9 reserves NATIONAL from 2002 (tests/version-matrix/reserved-words.json r85=false), so at
*> --std 85 `REPLACING NATIONAL` names a category-name COBOL-85's list does not contain and the
*> initialize-category-2002 construct row refuses it COBOL0900.
*> It compiles at 2002 and above — the category-name is conforming there, and with no national item in G it
*> simply selects no receiving operand (14.9.20.4 GR5c2), which is the rule's own answer and not a gap.
*> The '85 POSITIVE control is conformance-suite/cases/14.9.20-INITIALIZE/pb415_initialize_multi_category_85: the five classic
*> words, including a MULTI-category category-name, are COBOL-85 source and must compile there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A1 PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING NATIONAL DATA BY "z".
           STOP RUN.
*>--- test
*> id: pb415-initialize-value-bare-choice
*> rules: [FMT-14.9.20.2]
*> portable: unverified
*>---
*> kb/Work PB415 — ISO 14.9.20.2 draws the VALUE phrase as `{ ALL | category-name } TO VALUE`: a BRACE, and
*> 5.2.6.3 says "the syntax element contained within the braces or one of the alternatives contained within
*> the braces shall be explicitly specified or is implicitly selected". Nothing is implicitly selected here,
*> so ONE of ALL and a category-name shall be written and the bare `TO VALUE` below is NOT conforming source.
*> WHAT THIS WITNESS PINS: until PB415 this exact program COMPILED CLEAN and ran, the omission silently read
*> as ALL, defended by a code comment citing a "14.9.20.2 note 2" that subclause does not carry — it has no
*> notes at all, and the general rule that does mention ALL (14.9.20.4 GR2) answers what ALL MEANS, not
*> whether the choice may be omitted. Run this fixture against the pre-fix compiler and Assert.False(ok) reds.
*> The conforming spelling is `INITIALIZE G ALL TO VALUE` (or `ALL VALUE` — TO is not underlined).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415NBARE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A1 PIC X(3) VALUE "xyz".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G TO VALUE.
           STOP RUN.
*>--- test
*> id: dyn_initialize
*> rules: [GR-14.9.20.4-10]
*> accept: [2014]
*> portable: unverified
*>---
      *> INITIALIZE of the group that contains an OCCURS DYNAMIC table (data-model D9; §2023:14.9.20.4 GR10: "When a
      *> group containing a dynamic-capacity table is initialized, all the elements of the table up to current
      *> capacity, if any, are initialized"). Every occurrence up to the current capacity is initialized by the
      *> INITIALIZE statement's own stores -- the CATEGORY DEFAULTS (SPACES for alphanumeric, ZEROES for numeric),
      *> NOT the OCCURS grow-seed / VALUE clause -- and the current capacity is left unchanged. FROM 2: both
      *> occurrences, whose fields carry VALUE "XYZ"/55, become [   ]/00. The table element itself written with no
      *> subscript is refused (§2023:8.4.2.3.3 SR5; kb/Work PB6598, pb6598-initialize-dynamic-table-element-not-subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-INITIALIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2.
             10 WS-NAME PIC X(3) VALUE "XYZ".
             10 WS-QTY  PIC 9(2) VALUE 55.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAA" TO WS-NAME OF WS-ROW (1).
           MOVE 11 TO WS-QTY OF WS-ROW (1).
           MOVE "BBB" TO WS-NAME OF WS-ROW (2).
           MOVE 22 TO WS-QTY OF WS-ROW (2).
           DISPLAY "B1=[" WS-NAME OF WS-ROW (1) "][" WS-QTY OF WS-ROW (1) "]".
           INITIALIZE WS-TABLE.
           DISPLAY "A1=[" WS-NAME OF WS-ROW (1) "][" WS-QTY OF WS-ROW (1) "]".
           DISPLAY "A2=[" WS-NAME OF WS-ROW (2) "][" WS-QTY OF WS-ROW (2) "]".
           GOBACK.
END PROGRAM DYN-INITIALIZE.
*>--- test
*> id: pb393_initialize_dyn_group
*> rules: [GR-14.9.20.4-10]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.20.4 GR10: "When a group containing a dynamic-capacity table is
      *> initialized, all the elements of the table up to current capacity, if any, are initialized, whether or
      *> not the INITIALIZED phrase is present in the OCCURS clause, and the current capacity of the table is
      *> left unchanged."
      *> The table is grown to capacity 3 first, so "up to CURRENT capacity" is 3 - not the FROM 2 seed - and
      *> the AFTER line proves both halves of the rule at once: every one of the three elements is the
      *> 14.9.20.4 GR6c alphanumeric default SPACES, and CAP is still 3. The fixed member D-HDR is initialized
      *> in definition order (GR8) by the same walk.
      *> Before this fixture the child walk met the dynamic member on an explicit arm that staged COBOL1527
      *> loud - a deferral written before GR10 was read, since GR10 does not defer this case, it SPECIFIES it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393INIDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 GD.
          05 D-HDR PIC X(3).
          05 D-T   PIC X(2) OCCURS DYNAMIC CAPACITY IN D-CAP FROM 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HHH" TO D-HDR.
           MOVE "AA" TO D-T (1).
           MOVE "BB" TO D-T (2).
           MOVE "CC" TO D-T (3).
           MOVE D-CAP TO ED.
           DISPLAY "BEFORE CAP=[" ED "] H=[" D-HDR "] T=[" D-T (1)
               "][" D-T (2) "][" D-T (3) "]".
           INITIALIZE GD.
           MOVE D-CAP TO ED.
           DISPLAY "AFTER  CAP=[" ED "] H=[" D-HDR "] T=[" D-T (1)
               "][" D-T (2) "][" D-T (3) "]".
           GOBACK.
END PROGRAM PB393INIDYN.
*>--- test
*> id: pb415_initialize_category_set
*> rules: [GR-14.9.20.4-2, GR-14.9.20.4-5, GR-14.9.20.4-6, FMT-14.9.20.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.20.2 category-name IS A SET, and eight of its thirteen words were unspellable.
      *> The printed general format (licensed PDF p667 / folio 637) encloses THIRTEEN underlined category
      *> names in a BRACE carrying CHOICE INDICATORS; §2023:5.2.6.4 reads those "one or more of the alternatives
      *> contained within the choice indicators shall be specified, but any single alternative shall be
      *> specified only once". The grammar carried a single-alternative rule naming five, so this whole file
      *> was COBOL0001 before kb/Work PB415.
      *>
      *> EXPECTED VALUES, DERIVED BEFORE THE RUN:
      *> T1  REPLACING ALPHABETIC ALPHANUMERIC DATA BY "ZZ" — ONE category-name naming TWO categories
      *>     (§2023:5.2.6.4). GR5c2 qualifies AB (§2023:8.5.2.2 alphabetic) and AN (§2023:8.5.2.3 alphanumeric); §2023:14.9.20.4 GR6b's
      *>     sender is literal-1 "ZZ"; GR4's implicit MOVE left-justifies and space-fills to 3 → "ZZ ".
      *>     NU/NA/BO name no category in the phrase, so GR5c leaves them unchanged (GR5c4's premise is
      *>     false — the REPLACING phrase IS specified). → ZZ / ZZ / 123 / pqr / 0000
      *> T2  REPLACING NATIONAL DATA BY N"ab" — one of the eight words PB415 landed. Only NA is category
      *>     national (§2023:8.5.2.10); the implicit MOVE pads with the national space → "ab ". → ZZ/ZZ/123/ab /0000
      *> T3  REPLACING NATIONAL-EDITED DATA BY N"zz" — conforming source that matches NO receiving operand:
      *>     national-edited (§2023:8.5.2.11) is a DIFFERENT category from national (§2023:8.5.2.10), so §2023:14.9.20.4 GR5c.2 selects
      *>     nothing and every item is left unchanged. Nothing changes.
      *> T4  REPLACING BOOLEAN DATA BY B"11" — only BO is category boolean (§2023:8.5.2.5); the boolean MOVE
      *>     left-justifies and zero-fills right (§2023:14.9.25.3) → "1100".
      *> T5  TWO REPLACING items, the first again a two-category category-name: AB and AN take "Q" → "Q  ",
      *>     NU takes 7 → 007 (§2023:14.9.20.3 SR6 is satisfied — no category is repeated across the items).
      *> T6  ALL TO VALUE (the braced choice spelled in full, §2023:14.9.20.2 + §2023:5.2.6.3): GR5c1b qualifies every
      *>     item that carries a data-item format VALUE clause and GR6a3 restores that literal — AB/AN/NU/NA.
      *>     BO has no VALUE clause and is not one of GR5c1a's categorical categories, so it is NOT a
      *>     receiving operand and keeps T4's 1100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB415CATSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 AB PIC A(3) VALUE "abc".
          05 AN PIC X(3) VALUE "xyz".
          05 NU PIC 9(3) VALUE 123.
          05 NA PIC N(3) VALUE N"pqr".
          05 BO PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING ALPHABETIC ALPHANUMERIC DATA BY "ZZ".
           DISPLAY "T1=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           INITIALIZE G REPLACING NATIONAL DATA BY N"ab".
           DISPLAY "T2=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           INITIALIZE G REPLACING NATIONAL-EDITED DATA BY N"zz".
           DISPLAY "T3=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           INITIALIZE G REPLACING BOOLEAN DATA BY B"11".
           DISPLAY "T4=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           INITIALIZE G REPLACING ALPHABETIC ALPHANUMERIC DATA BY "Q"
                                  NUMERIC DATA BY 7.
           DISPLAY "T5=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           INITIALIZE G ALL TO VALUE.
           DISPLAY "T6=[" AB "][" AN "][" NU "][" NA "][" BO "]".
           GOBACK.
END PROGRAM PB415CATSET.
*>--- test
*> id: pb419-initialize-resume-below-2002
*> rules: [GR-14.9.20.4-3]
*> portable: unverified
*>---
      *> kb/Work PB419 - the edition floor of the per-implicit-statement resumption boundary.
      *>
      *> ISO 14.9.20.4 GR3's SECOND sentence ("If an implicit INITIALIZE statement results in the execution of
      *> a declarative procedure that executes a RESUME statement with the NEXT STATEMENT phrase, processing
      *> resumes at the next implicit INITIALIZE statement, if any") can only be reached through the
      *> exception-condition mechanism: >>TURN (7.3.25), USE AFTER EXCEPTION CONDITION (14.9.49 Format 3) and
      *> the RESUME statement (14.9.33).  All three are ISO/IEC 1989:2002 introductions, so at COBOL-85 this
      *> source does not describe a program at all and the compiler must say so rather than silently ignoring
      *> the directive and running the INITIALIZE unchecked.  The FIRST sentence of GR3 (several identifier-1
      *> behave as separate INITIALIZE statements in source order) IS 85 text and keeps working there - it is
      *> the RESUMPTION POINT, and only that, which has no COBOL-85 arm.
      *>
      *> The positive twin is 2002/pb419_initialize_resume_boundary.cob.  The rejection is reported at the
      *> FIRST construct the edition does not have, the >>TURN directive on line 1 of the program text.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB419INIRES85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 EN PIC 9(3) VALUE 111.
       01 A1   PIC 9(3) VALUE 222.
       01 A2   PIC 9(3) VALUE 333.
       01 BADX PIC 9(2) VALUE 9.
       01 D    PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HBOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       HBOUND-P.
           ADD 1 TO D.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INITIALIZE EN (BADX) A1 A2.
           DISPLAY "A=" D " " A1 " " A2.
           STOP RUN.
*>--- test
*> id: pb419_initialize_resume_boundary
*> rules: [GR-14.9.20.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB419 - the PER-IMPLICIT-STATEMENT RESUMPTION BOUNDARY of a multi-operand INITIALIZE.
      *>
      *> ISO 14.9.20.4 GR3, both sentences: "If more than one identifier-1 is specified in an INITIALIZE
      *> statement, the result of executing this INITIALIZE statement is the same as if a separate INITIALIZE
      *> statement had been written for each identifier-1 in the same order as specified in the INITIALIZE
      *> statement.  If an implicit INITIALIZE statement results in the execution of a declarative procedure
      *> that executes a RESUME statement with the NEXT STATEMENT phrase, processing resumes at the next
      *> implicit INITIALIZE statement, if any."
      *>
      *> The second sentence is operative only because 14.9.33.4 GR2 a) leaves room for it - "the implicit
      *> CONTINUE statement immediately follows the end of the statement that was executing when control was
      *> transferred to the exception processing procedure UNLESS GENERAL RULES ASSOCIATED WITH THE APPLICABLE
      *> STATEMENT SPECIFY OTHERWISE" - and GR3 is exactly such a general rule.
      *>
      *> WHY 2002 IS THE INTRODUCING EDITION.  GR3's first sentence is COBOL-85 text, but the second one can
      *> only be exercised by a RESUME statement (14.9.33) reached through a USE AFTER EXCEPTION CONDITION
      *> declarative under >>TURN (7.3.25) - the whole exception-condition mechanism, which arrives in
      *> ISO/IEC 1989:2002.  negative/pb419-initialize-resume-below-2002.cob is the same source one edition
      *> lower, where the construct does not exist.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN.  BADX is 9 and E OCCURS 3 TIMES, so every
      *> reference to EN (BADX) is a subscript outside 1..3: 8.4.2.3.4 GR2 sets EC-BOUND-SUBSCRIPT, Table 13
      *> makes it Fatal, the declarative runs (it counts itself in D) and RESUME AT NEXT STATEMENT ends it.
      *> 14.9.20.4 GR6c gives every un-REPLACED numeric receiver the figurative constant ZERO, so an
      *> identifier-1 that IS initialized ends at 000.
      *>
      *>   A=01 000 000  the raise is in the FIRST implicit INITIALIZE; GR3 resumes at the next implicit
      *>                 INITIALIZE, so A1 AND A2 are both still initialized.  (Before PB419 the resumption
      *>                 point was the end of the whole statement and this line read "01 222 333".)
      *>   B=01 000 000  the raise is in the MIDDLE implicit INITIALIZE: A1 ran before it, A2 is the "next
      *>                 implicit INITIALIZE" GR3 resumes at.
      *>   C=01 000      the raise is in the LAST implicit INITIALIZE, so GR3's "if any" is not satisfied and
      *>                 14.9.33.4 GR2 a)'s implicit CONTINUE after the statement is what remains; A1 ran
      *>                 first and is initialized.
      *>   D=01 777      the one-operand control: GR3's "more than one" premise is false, so the statement is
      *>                 its own single implicit INITIALIZE and 14.9.33.4 GR2 a)'s implicit CONTINUE after it
      *>                 is the resumption point.  A1 is not an operand of it and keeps the 777 a MOVE put
      *>                 there, which is what proves the run reached this DISPLAY at all.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB419INIRES02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 EN PIC 9(3) VALUE 111.
       01 A1   PIC 9(3) VALUE 222.
       01 A2   PIC 9(3) VALUE 333.
       01 BADX PIC 9(2) VALUE 9.
       01 D    PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HBOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       HBOUND-P.
           ADD 1 TO D.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INITIALIZE EN (BADX) A1 A2.
           DISPLAY "A=" D " " A1 " " A2.
           MOVE 0 TO D.
           MOVE 444 TO A1.
           MOVE 555 TO A2.
           INITIALIZE A1 EN (BADX) A2.
           DISPLAY "B=" D " " A1 " " A2.
           MOVE 0 TO D.
           MOVE 666 TO A1.
           INITIALIZE A1 EN (BADX).
           DISPLAY "C=" D " " A1.
           MOVE 0 TO D.
           MOVE 777 TO A1.
           INITIALIZE EN (BADX).
           DISPLAY "D=" D " " A1.
           GOBACK.
END PROGRAM PB419INIRES02.
*>--- test
*> id: pb420-initialize-float-to-value-85
*> rules: [GR-14.9.20.4-4]
*> portable: unverified
*>---
*> kb/Work PB420 — the EDITION EDGE of the arm the '85 positive cannot reach. USAGE COMP-2 is COBOL-85
*> latitude (13.18.60.4 GR13's implementor-defined float usages) and the group below is otherwise ordinary
*> COBOL-85 source, so the ONLY thing this program asks for beyond the edition is the INITIALIZE VALUE
*> phrase itself: ISO 14.9.20.2's general format acquired `[ ALL | category-name ] TO VALUE` at COBOL-2002,
*> and with it general rule 5c1 and general rule 6a, the operand-selection and sender rules that phrase
*> carries. At --std 85 the initialize-to-value construct row refuses it, COBOL0831.
*> It compiles and runs at 2002 and above — the positive witness for the same statement over the same
*> receiver kind is conformance-suite/cases/14.9.20-INITIALIZE/pb420_initialize_float_value_default_2002, whose V1 arm reads the
*> VALUE clause's literal back out of the float leaves; and the COBOL-85-reachable half of GR4's implicit
*> MOVE into a float receiver (the REPLACING phrase and the bare form) is
*> conformance-suite/cases/14.9.20-INITIALIZE/pb420_initialize_float_receiver_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB420NV85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 F USAGE COMP-2 VALUE 2.5.
          05 N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G ALL TO VALUE.
           STOP RUN.
*>--- test
*> id: initialize_program_pointer
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> CA2 (CONFORMANCE-FIX-QUEUE): INITIALIZE of a data-pointer / program-pointer / object-reference item
      *> emits an implicit SET ... TO the predefined NULL (ISO 14.9.20.4 GR4/GR6c), NOT a MOVE. Pre-fix,
      *> INITIALIZE of these categories emitted nothing, so the item kept its prior value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ENTRY "INITSUB".
           IF PP = NULL DISPLAY "BEFORE-NULL" ELSE DISPLAY "BEFORE-SET" END-IF.
           INITIALIZE PP.
           IF PP = NULL DISPLAY "AFTER-NULL" ELSE DISPLAY "AFTER-SET" END-IF.
           GOBACK.
       END PROGRAM INITPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITSUB.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM INITSUB.
*>--- test
*> id: initialize-message-tag
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-5, GR-14.9.20.4-6, FMT-14.9.20.2, SR-14.9.20.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 - INITIALIZE of a message-tag data item (ISO 14.9.20). GR4: "If the category of a
      *> receiving-operand is data-pointer, function-pointer, message-tag, object-reference, or program-pointer,
      *> the implicit statement is SET receiving-operand TO sending-operand" (cite.py --check 14.9.20.4 OK, 4);
      *> GR6 c) 1. names the sending-operand of a message-tag receiver for the bare form, DEFAULT and the
      *> VALUE phrase as the predefined NULL (GR6: "Message-tag | Predefined content NULL"), and GR5 c) 1. a. makes
      *> a message-tag item a receiving-operand under the VALUE phrase unconditionally. REPLACING MESSAGE-TAG DATA
      *> BY identifier-2 is the implicit SET with identifier-2 as the sender (GR6 b)), valid when identifier-2 is a
      *> message-tag item (SR3, SR4).
      *> Every initialization here leaves the NULL content, which the relation `= NULL` observes. A tag copied by
      *> REPLACING from another NULL tag is NULL too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITMSGTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(2).
          05 TGT USAGE MESSAGE-TAG.
       01 G1 TYPE TG.
       01 T1 USAGE MESSAGE-TAG.
       01 T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE T1
           IF T1 = NULL DISPLAY "BARE NULL" END-IF
           INITIALIZE T1 ALL TO VALUE
           IF T1 = NULL DISPLAY "VALUE NULL" END-IF
           INITIALIZE T1 WITH FILLER ALL TO VALUE THEN TO DEFAULT
           IF T1 = NULL DISPLAY "DEFAULT NULL" END-IF
           INITIALIZE T1 REPLACING MESSAGE-TAG DATA BY T2
           IF T1 = NULL DISPLAY "REPLACING NULL" END-IF
           INITIALIZE G1
           IF TGT OF G1 = NULL DISPLAY "GROUP NULL" END-IF
           INITIALIZE G1 REPLACING MESSAGE-TAG DATA BY T2
           IF TGT OF G1 = T2 DISPLAY "GROUP REPLACING" END-IF
           GOBACK.
       END PROGRAM INITMSGTAG.
*>--- test
*> id: pb420_initialize_float_value_default_2002
*> rules: [GR-14.9.20.4-4, GR-14.9.20.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB420 — the SAME ISO 14.9.20.4 GR4 implicit MOVE into a floating-point receiver, over the
      *> phrases and usages COBOL-2002 introduced, which the '85 witness
      *> (conformance-suite/cases/14.9.20-INITIALIZE/pb420_initialize_float_receiver_85) cannot express: the VALUE phrase
      *> (`ALL TO VALUE`), the DEFAULT phrase (`THEN TO DEFAULT`), and the FLOAT-SHORT / FLOAT-LONG /
      *> FLOAT-EXTENDED usage words of 13.18.60. The rule is edition-invariant — GR4 splits on the RECEIVER's
      *> category and a float item is category NUMERIC (8.5.2.4), so the implicit statement is
      *> "MOVE sending-operand TO receiving-operand" — but which items are receiving-operands, and what the
      *> sender is, is exactly what these phrases change, so each arm is measured separately.
      *>
      *> EXPECTED, DERIVED FROM THE RULE BEFORE THE RUN:
      *>   V1  ALL TO VALUE over a group whose three leaves all carry a data-item format VALUE clause.
      *>       GR5c1 qualifies each ("the VALUE phrase is specified, the category of the elementary data item
      *>       is one of the categories specified or implied in the VALUE phrase" — ALL implies all of them,
      *>       GR2 — "and … b. A data-item format VALUE clause is specified"). GR6a3 then makes the sender
      *>       "a literal that, when moved to the receiving-operand with a MOVE statement, produces the same
      *>       result as the initial value of the data item as produced by the application of the VALUE
      *>       clause" -> 1.5 into FLOAT-SHORT, 2.25 into FLOAT-LONG (both exact in binary32 and binary64),
      *>       and 008 into PIC 9(3).
      *>   V2  ALL TO VALUE over a group whose FLOAT-EXTENDED leaf has NO VALUE clause. GR5c1b's premise is
      *>       false for that leaf, so it is NOT a receiving-operand at all and 6.5 survives untouched, while
      *>       its VALUE-bearing sibling takes 3.25. This is the arm that proves the statement selects
      *>       operands by the rule rather than by the receiver's usage.
      *>   V3  THEN TO DEFAULT over the V1 group. GR5c3 ("The DEFAULT phrase is specified") makes every
      *>       possible receiving-operand one, but GR6a's premise — qualifying BECAUSE OF THE VALUE PHRASE —
      *>       is false when no VALUE phrase is written, and GR6b's is false with no REPLACING phrase, so
      *>       GR6c's table decides: a NUMERIC receiving operand takes "Figurative constant ZEROES". The
      *>       VALUE clauses are therefore NOT reinstated -> 0 / 0 / 000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB420FV02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 FS USAGE FLOAT-SHORT VALUE 1.5.
          05 FL USAGE FLOAT-LONG VALUE 2.25.
          05 N PIC 9(3) VALUE 8.
       01 H.
          05 HV USAGE FLOAT-LONG VALUE 3.25.
          05 HX USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 9.75 TO FS.
           MOVE 9.75 TO FL.
           MOVE 111 TO N.
           INITIALIZE G ALL TO VALUE.
           DISPLAY "V1=[" FS "][" FL "][" N "]".
           MOVE 9.75 TO HV.
           MOVE 6.5 TO HX.
           INITIALIZE H ALL TO VALUE.
           DISPLAY "V2=[" HV "][" HX "]".
           INITIALIZE G THEN TO DEFAULT.
           DISPLAY "V3=[" FS "][" FL "][" N "]".
           GOBACK.
END PROGRAM PB420FV02.
*>--- test
*> id: pb3597-initialize-with-filler-replacing-boolean-below-2002
*> rules: [GR-14.9.20.4-5]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of conformance-suite/cases/14.9.20-INITIALIZE/
      *> pb3597_initialize_with_filler_replacing_boolean_in_a_table_pad and pb3597_bit_run_tail_beside_a_redefines_canonical.
      *> The filler bits those two cases reset are 8.5.1.6.3's, and their antecedent is a data item of USAGE BIT - boolean
      *> data, which with the PICTURE symbol 1 is a COBOL-2002 introduction.  Below 2002 the group is refused at its DATA
      *> DIVISION entry, so no bit table exists and no filler between its occurrences can.
      *> Witness for kb/Work PB3597.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3597NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G-T PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
           05  G-X PIC X.
       PROCEDURE DIVISION.
           INITIALIZE G WITH FILLER REPLACING BOOLEAN DATA BY B"1"
           STOP RUN.
