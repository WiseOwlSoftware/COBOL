*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb555-false-equals-value
*> rules: [SR-13.18.63.3-27]
*> portable: unverified
*>---
*> kb/Work PB555 — arm: ISO 13.18.63.3 SR27, FIRST SENTENCE (the unconditional one).
*> "The value of literal-4 shall not be equal to the value of any occurrence of literal-2."
*> That sentence carries NO class qualifier and NO THROUGH precondition, so it applies to a plain
*> singleton VALUE list like this one. literal-4 = 1 is literal-2, so `SET CN TO FALSE` would place a
*> value for which 13.18.63.4 GR20's own NOTE 3 says the condition is TRUE — the statement would be a
*> no-op that reads as a state change. COBOL2048.
*> Rejected at 85 as well, and the .err deliberately pins the SR27 TEXT rather than a code: at 85 the
*> phrase ALSO draws COBOL0900 (a COBOL-2002 introduction, row value-false-phrase-2002), so this
*> case fails the day the introduction gate starts SHORT-CIRCUITING the syntax-rule screen behind it —
*> a syntax rule applies to source as written at every edition. MEASURED at all four.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB555A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC 9 VALUE 1.
   88 CN VALUE 1 WHEN SET TO FALSE IS 1.
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
*>--- test
*> id: pb920-false-value-crosses-edited-image
*> rules: [SR-13.18.63.3-27]
*> portable: unverified
*>---
*> kb/Work PB920 - ISO 1989:2023 13.18.63.3 SR27, the CROSS-CLASS arm. "The value of literal-4 shall not be
*> equal to the value of any occurrence of literal-2." The rule says VALUE. It does not say SPELLING and it
*> does not say CLASS - and on a NUMERIC-EDITED subject one value has two spellings, so a screen that
*> compared only same-kind pairs could not see this entry at all.
*> SR6: "If the item is of category numeric-edited, then, subject to Syntax rules 2 and 3, literals in
*> formats 1, 2, and 4 of the VALUE clause may be numeric when they shall be converted to their
*> numeric-edited forms according to the rules for the MOVE statement" - so the numeric literal 10 over
*> PIC ZZ9.99 IS the six characters " 10.00", which is exactly what literal-2 spells.
*> 8.8.4.2.1 NOTE states the consequence the screen has to predict: "All comparisons involving
*> numeric-edited data items are alphanumeric or national comparisons, including when the associated VALUE
*> clause is a numeric literal", and 8.8.4.5.3 GR2 makes the condition-name test one of those comparisons.
*> MEASURED before the fix: this program compiled with NO diagnostic, ran, and `SET X-TEN TO FALSE` left the
*> condition TRUE (it printed X-STILL-TRUE and XF=[ 10.00]) - a wrong answer under a row that read CONFORMS.
*> THE BAND IS 2002+, WHICH IS WHERE THE PHRASE EXISTS. The WHEN SET TO FALSE phrase and SET condition-name
*> TO FALSE are both COBOL-2002 additions, so at --std 85 this entry draws the two COBOL0900 gates ON TOP
*> of SR27 (MEASURED: three diagnostics) - a reject that would pass for the wrong reason, so 85 is left out.
*> MEASURED at 2002 and 2014: COBOL2048 alone. Note that a numeric literal-2 on a numeric-edited subject
*> is NOT edition-gated in format 3 the way the format-1 twin is (negative/pb560-numeric-edited-value-below-
*> 2023 pins that one at COBOL0900); that asymmetry is a REGISTERED lead, and it cannot make this case
*> pass for the wrong reason either way, because the SR27 screen runs at every edition alongside any gate.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB920A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC ZZ9.99.
   88 X-TEN VALUE " 10.00" WHEN SET TO FALSE IS 10.
PROCEDURE DIVISION.
    SET X-TEN TO FALSE.
    STOP RUN.
*>--- test
*> id: pb920-false-value-crosses-edited-image-mirrored
*> rules: [SR-13.18.63.3-27]
*> portable: unverified
*>---
*> kb/Work PB920 - the MIRRORED spelling of negative/pb920-false-value-crosses-edited-image, and it is here
*> because it is the arm that answers "which arm did you fix?". literal-2 is now the NUMERIC literal and
*> literal-4 the alphanumeric one, so a screen keyed on literal-2's class alone - SR27 a) versus b) - would
*> take the OTHER branch and could still miss the pair. ISO 13.18.63.3 SR6 gives the numeric literal 10 the
*> edited image " 10.00" over PIC ZZ9.99, so the two operands name ONE value whichever way round they are
*> written, and SR27's unconditional first sentence forbids it: "The value of literal-4 shall not be equal
*> to the value of any occurrence of literal-2."
*> THE BAND IS 2002+, for the same reason as its twin: WHEN SET TO FALSE and SET condition-name TO FALSE are
*> COBOL-2002 additions, so at --std 85 the two COBOL0900 edition gates fire on top of SR27 and the case
*> would pass for the wrong reason. MEASURED at 2002 and 2014: COBOL2048 alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB920B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC ZZ9.99.
   88 X-TEN VALUE 10 WHEN SET TO FALSE IS " 10.00".
PROCEDURE DIVISION.
    SET X-TEN TO FALSE.
    STOP RUN.
*>--- test
*> id: pb920_false_value_cross_class_distinct
*> rules: [SR-13.18.63.3-27]
*> accept: [2023]
*> portable: unverified
*>---
      *> !! SR27 IS A DISTINCTNESS SCREEN, NOT A CROSS-CLASS BAN. kb/Work PB920 — the POSITIVE half of
      *> negative/pb920-false-value-crosses-edited-image and its mirrored twin.
      *>
      *> ISO 13.18.63.3 SR27, first sentence: "The value of literal-4 shall not be equal to the value of
      *> any occurrence of literal-2."  The rule forbids an EQUAL pair; it says nothing about the two
      *> literals being written in the same class.  On a numeric-edited subject SR6 gives a numeric
      *> literal the edited image it would receive from a MOVE ("...literals in formats 1, 2, and 4 of the
      *> VALUE clause may be numeric when they shall be converted to their numeric-edited forms according
      *> to the rules for the MOVE statement"), and 8.8.4.2.1's NOTE makes the comparison that follows an
      *> alphanumeric one: "All comparisons involving numeric-edited data items are alphanumeric or
      *> national comparisons, including when the associated VALUE clause is a numeric literal".  So a
      *> cross-spelling pair whose IMAGES DIFFER is conforming source and shall compile — this program is
      *> what stops the screen from being made unconditionally loud over every mixed pair.
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   X (PIC ZZ9.99): 14.9.39.4 GR6 places literal-2 " 10.00" as written (SR7 takes an alphanumeric
      *>     literal on a numeric-edited item as the edited form the programmer wrote) -> X = " 10.00" and
      *>     8.8.4.5.3 GR2 makes X-TEN TRUE.  14.9.39.4 GR7 then places literal-4 = 11 "according to the rules for
      *>     the VALUE clause", i.e. through SR6: 11 over ZZ9.99 edits to " 11.00" -> X = " 11.00", and
      *>     the relation " 11.00" = " 10.00" is false, so X-TEN is FALSE.  The two images differ, which
      *>     is exactly why SR27 does not reach this entry.
      *>   Y (PIC ZZ9.99): the mirrored spelling.  literal-2 = 10 edits to " 10.00"; literal-4 is the
      *>     alphanumeric "  0.00" (ZZ9.99 over the value zero suppresses both Z positions), and
      *>     " 10.00" <> "  0.00", so the pair is distinct in the other direction too.
      *>   N (PIC 9(3)): SR27 a)'s algebraic arm on a NUMERIC subject — 5 and 7 are unequal numbers, so
      *>     the entry stands; GR6 stores 005 and GR7 stores 007 (13.18.63.3 SR2, no truncation).
      *>   A (PIC X(3)): SR27 b)'s character arm under the native runtime collating sequence — "ABC" and
      *>     "ZZZ" are unequal, so the entry stands; 8.8.4.2.7's equal-length comparison decides the IFs.
      *>
      *> The FALSE phrase and SET condition-name TO FALSE are a COBOL-2002 introduction; this program is
      *> in the 2023 corpus because its first two items rest on SR6's numeric literal over a
      *> numeric-edited item, which Annex E.3.3 item 43 dates to COBOL-2023
      *> (negative/pb560-numeric-edited-value-below-2023 pins that edge).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB920XDIST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X               PIC ZZ9.99.
           88  X-TEN       VALUE " 10.00" WHEN SET TO FALSE IS 11.
       01  Y               PIC ZZ9.99.
           88  Y-TEN       VALUE 10 WHEN SET TO FALSE IS "  0.00".
       01  N               PIC 9(3).
           88  N-FIVE      VALUE 5 WHEN SET TO FALSE IS 7.
       01  A               PIC X(3).
           88  A-ABC       VALUE "ABC" WHEN SET TO FALSE IS "ZZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           SET X-TEN TO TRUE
           DISPLAY "XT=[" X "]"
           IF X-TEN DISPLAY "XT-ON=yes" ELSE DISPLAY "XT-ON=no" END-IF
           SET X-TEN TO FALSE
           DISPLAY "XF=[" X "]"
           IF X-TEN DISPLAY "XF-ON=yes" ELSE DISPLAY "XF-ON=no" END-IF
           SET Y-TEN TO TRUE
           DISPLAY "YT=[" Y "]"
           SET Y-TEN TO FALSE
           DISPLAY "YF=[" Y "]"
           IF Y-TEN DISPLAY "YF-ON=yes" ELSE DISPLAY "YF-ON=no" END-IF
           SET N-FIVE TO TRUE
           DISPLAY "NT=[" N "]"
           SET N-FIVE TO FALSE
           DISPLAY "NF=[" N "]"
           IF N-FIVE DISPLAY "NF-ON=yes" ELSE DISPLAY "NF-ON=no" END-IF
           SET A-ABC TO TRUE
           DISPLAY "AT=[" A "]"
           SET A-ABC TO FALSE
           DISPLAY "AF=[" A "]"
           IF A-ABC DISPLAY "AF-ON=yes" ELSE DISPLAY "AF-ON=no" END-IF
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB920XDIST.
*>--- test
*> id: pb555_typedef_condition_clone
*> rules: [SR-13.18.63.3-27, SR-13.18.63.3-31, SR-13.18.63.3-32, GR-13.18.63.4-20]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! A TYPEDEF CLONE CARRIES THE WHOLE FORMAT-3 STATE, NOT JUST THE VALUE SET
      *> kb/Work PB555, sibling sweep. ISO 13.18.58.4 GR1 makes a type's condition-names part of the
      *> type, so cloning one onto a TYPE-referencing item must reproduce every constituent
      *> 13.18.63.2 format 3 prints. The clone copier used to copy the VALUE set and NOTHING else.
      *>
      *> ⛔ THE DROPPED ALPHABET WAS A SILENT WRONG ANSWER, AND THIS PROGRAM IS THE MEASUREMENT.
      *> Under MYALPH the ordinals are Z=1, Y=2, X=3, A=4, so "Z" THRU "X" is ASCENDING and CONTAINS
      *> "Y". Under the NATIVE sequence the same written range is INVERTED ('Z'=0x5A after 'X'=0x58)
      *> and 14.7.8 GR2 makes it EMPTY. So the two orderings give OPPOSITE answers for G1 = "Y",
      *> and a clone that lost the IN alphabet-name-1 phrase answered HI-G=no where the template
      *> answers HI-G=yes. MEASURED both ways on this program.
      *>
      *> Expected values, computed from the standard.
      *>   G1 = "Y". 14.7.8 GR2 orders "Z" THRU "X" in MYALPH -> "Y" is inside -> HI-G is TRUE
      *>   (8.8.4.5.1: the conditional variable's value is one of the values associated with the
      *>   condition-name).
      *>   SET HI-G TO FALSE places literal-4 (13.18.63.4 GR20 / 14.9.39.4 GR7) -> G1 = "A".
      *>   "A" is OUTSIDE "Z" THRU "X" under MYALPH (ordinal 4 > 3), which is 13.18.63.3 SR27 b)
      *>   satisfied, so HI-G is then FALSE.
      *>   SET HI-G TO TRUE places the first VALUE literal, the range start (14.9.39.4 GR6) -> "Z",
      *>   and HI-G is TRUE again.
      *> The FALSE phrase and the SET ... TO FALSE arm are a COBOL-2002 introduction, which is why
      *> this program lives in the 2002 corpus.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB555TDCL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYALPH IS "Z" "Y" "X" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-GRADE     TYPEDEF PIC X.
           88  HI-G    VALUE "Z" THRU "X" IN MYALPH WHEN SET TO FALSE IS "A".
       01  G1          TYPE T-GRADE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Y" TO G1
           IF HI-G DISPLAY "HI0=yes" ELSE DISPLAY "HI0=no" END-IF
           SET HI-G TO FALSE
           DISPLAY "G1A=" G1
           IF HI-G DISPLAY "HI1=yes" ELSE DISPLAY "HI1=no" END-IF
           SET HI-G TO TRUE
           DISPLAY "G1B=" G1
           IF HI-G DISPLAY "HI2=yes" ELSE DISPLAY "HI2=no" END-IF
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB555TDCL.
*>--- test
*> id: pb555-false-in-collated-range
*> rules: [SR-13.18.63.3-27, SR-13.18.63.3-32]
*> portable: unverified
*>---
*> kb/Work PB555 — arm: ISO 13.18.63.3 SR27 b), the COLLATED range. "when literal-2 is of class
*> alphanumeric or national, and the runtime collating sequence is known, the value of literal-4 shall
*> not be equal to the value of any literal-2 or any value in the range of any occurrence of literal-2
*> through literal-3, inclusive."
*> ⛔ THIS CASE IS UNREACHABLE UNDER THE NATIVE SEQUENCE, WHICH IS THE POINT. Under MYALPH the ordinals
*> are Z=1, Y=2, X=3, A=4, so "Z" THRU "X" is an ASCENDING range that CONTAINS "Y" — and literal-4 =
*> "Y" is therefore a value the condition-name is TRUE for. Under the native sequence the same written
*> range is INVERTED ('Z'=0x5A collates after 'X'=0x58), 14.7.8 GR2 makes it EMPTY, and no literal-4
*> could ever be inside it: a compiler that ignored the IN alphabet-name-1 phrase, or that weighed the
*> range natively, would accept this program. It pins that the SR27 screen consults the sequence
*> 14.7.8 GR2 gives the range, through the SAME CobolCollation.Compare the generated program uses.
*> COBOL2048. Its conforming twin (literal-4 = "A", outside the range) is exercised by
*> conformance-suite/cases/13.18.63-VALUE/pb555_value_false_phrase's native-ordered leg.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB555B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET MYALPH IS "Z" "Y" "X" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC X VALUE "Y".
   88 CN VALUE "Z" THRU "X" IN MYALPH WHEN SET TO FALSE IS "Y".
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
*>--- test
*> id: pb555_value_false_phrase
*> rules: [SR-13.18.63.3-27, SR-13.18.63.3-32, GR-13.18.63.4-20, SR-14.9.39.3-7, GR-14.9.39.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! FORMAT 3's THIRD OPERAND-BEARING CONSTITUENT: literal-4 IS BOUND, SCREENED AND STORED
      *> kb/Work PB555. ISO 13.18.63.2 format 3 prints three operand positions after VALUE/VALUES -
      *> the `literal-2 [THROUGH literal-3]` group, `[ IN alphabet-name-1 ]`, and, on the line below,
      *> `[ WHEN SET TO FALSE IS literal-4 ]`. The model carried the first two; literal-4 was parsed,
      *> category-screened and then DISCARDED, which held two rules shut at once: 13.18.63.3 SR27 had
      *> nothing to compare against, and `SET condition-name TO FALSE` had no value to store, so it
      *> staged loud (COBOL1756) and aborted the run unit.
      *>
      *> Expected values, computed from the standard.
      *> 13.18.63.4 GR20: "When a condition-name is referenced in a 'SET condition-name TO FALSE'
      *> statement, the value of literal-4 from the FALSE phrase is placed in the associated
      *> conditional-variable." 14.9.39.4 GR7 states the same store from the SET statement's side, in
      *> the SAME words 14.9.39.4 GR6 uses for the TRUE phrase - so TO TRUE and TO FALSE differ only
      *> in WHICH literal is placed.
      *> 8.8.4.5.1 tests a conditional variable "to determine whether or not its value is equal to one
      *> of the values associated with condition-name-1".
      *>
      *>   ST starts at 1.        IS-ON (VALUE 1, FALSE 8)    -> TRUE.
      *>   SET IS-ON TO FALSE  -> GR20 places 8; 8 is not 1   -> ST=8, IS-ON FALSE.
      *>   SET IS-ON TO TRUE   -> GR6 places the first VALUE  -> ST=1, IS-ON TRUE.
      *>   IN-BAND has VALUES 2 THRU 4 and literal-4 = 9. SR27 a) is satisfied (9 is outside 2..4).
      *>   SET IN-BAND TO TRUE -> GR6's "first literal" is the range START -> ST=2, IN-BAND TRUE.
      *>   SET IN-BAND TO FALSE-> GR7 places 9                -> ST=9, IN-BAND FALSE.
      *>   GRADE is PIC X. HIGH-GRADE has VALUES "A" THRU "C" and literal-4 = "F". Under the NATIVE
      *>   sequence 8.8.4.2.7 orders "A" < "C" and "F" is above both, so SR27 b) is satisfied.
      *>   SET HIGH-GRADE TO FALSE -> "F"; SET HIGH-GRADE TO TRUE -> the range start "A".
      *> The FALSE phrase and the SET ... TO FALSE arm are a COBOL-2002 introduction (constructs.json
      *> rows value-false-phrase-2002 / set-condition-false-2002), which is why this program lives in
      *> the 2002 corpus; negative/pb555-set-false-below-2002 pins the edge below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB555VALF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST              PIC 9 VALUE 1.
           88  IS-ON       VALUE 1 WHEN SET TO FALSE IS 8.
           88  IN-BAND     VALUES ARE 2 THRU 4 WHEN SET TO FALSE IS 9.
       01  GRADE           PIC X VALUE "B".
           88  HIGH-GRADE  VALUE "A" THRU "C" WHEN SET TO FALSE IS "F".
       PROCEDURE DIVISION.
       MAIN-P.
           IF IS-ON DISPLAY "ON0=yes" ELSE DISPLAY "ON0=no" END-IF
           SET IS-ON TO FALSE
           DISPLAY "ST1=" ST
           IF IS-ON DISPLAY "ON1=yes" ELSE DISPLAY "ON1=no" END-IF
           SET IS-ON TO TRUE
           DISPLAY "ST2=" ST
           IF IS-ON DISPLAY "ON2=yes" ELSE DISPLAY "ON2=no" END-IF
           SET IN-BAND TO TRUE
           DISPLAY "ST3=" ST
           IF IN-BAND DISPLAY "BAND3=yes" ELSE DISPLAY "BAND3=no" END-IF
           SET IN-BAND TO FALSE
           DISPLAY "ST4=" ST
           IF IN-BAND DISPLAY "BAND4=yes" ELSE DISPLAY "BAND4=no" END-IF
           IF HIGH-GRADE DISPLAY "HG0=yes" ELSE DISPLAY "HG0=no" END-IF
           SET HIGH-GRADE TO FALSE
           DISPLAY "GR1=" GRADE
           IF HIGH-GRADE DISPLAY "HG1=yes" ELSE DISPLAY "HG1=no" END-IF
           SET HIGH-GRADE TO TRUE
           DISPLAY "GR2=" GRADE
           IF HIGH-GRADE DISPLAY "HG2=yes" ELSE DISPLAY "HG2=no" END-IF
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB555VALF.
*>--- test
*> id: pb728-cond-name-bit-group-through
*> rules: [SR-13.18.63.3-29]
*> portable: unverified
*>---
*> ISO 13.18.63.3 SR29: "If the category of the subject of the entry is boolean, the THROUGH phrase shall not
*> be specified." 13.18.29.4 GR1 b) makes the antecedent real for a GROUP: "a bit group is treated as though it
*> were an elementary data item of usage bit and class and category boolean described with PICTURE 1(m)". So a
*> GROUP-USAGE BIT conditional variable is category boolean and SR29 bars THROUGH on it, exactly as it does on
*> the elementary twin. The screen used to read the raw PICTURE, which a group does not have, so only the
*> elementary arm was enforced (kb/Work PB575 + PB728).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB728A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GB GROUP-USAGE BIT.
   88 GB-RANGE VALUE B"000" THRU B"111".
   05 GB-A PIC 1(3) USAGE BIT.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb3567-value-plus-float-literal-unsigned-subject
*> rules: [SR-13.18.63.3-3]
*> portable: unverified
*>---
*> kb/Work PB3567, review round 1 (R1-1) - the FLOATING-POINT spelling of a signed literal is refused by an UNSIGNED
*> subject exactly as the fixed-point spelling is (pb3567-value-plus-literal-unsigned-subject).
*> ISO 1989:2023 8.3.3.3.3 2) - "If the significand is signed, the floating-point numeric literal is considered to be
*> signed" - and 13.18.63.3 SR3 - "If a signed numeric literal is specified, the subject of the entry shall be either a
*> signed numeric data item or a numeric-edited data item with a representation of a sign." The expansion of a
*> floating-point literal to its exact fixed-point value (8.3.3.3.3 GR5) dropped a leading '+', so SR3 was never asked.
*> U1 is an unsigned item whose literal (1.5) is representable, so only SR3 refuses it; U2 is the zero-valued
*> spelling (SR3 has no sign-value carve-out); U3 is an unsigned conditional variable whose level-88 set names
*> +1.0E+1. Each shall be refused at every edition (COBOL1625).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3567PLUSF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U1 PIC 9(4)V9 VALUE +1.5E+0.
01 U2 PIC 9(4) VALUE +0.0E+0.
01 U3 PIC 9(4).
   88 U3-A VALUE +1.0E+1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "U1 [" U1 "] U2 [" U2 "] U3 [" U3 "]"
    STOP RUN.
*>--- test
*> id: pb3567-value-plus-literal-unsigned-subject
*> rules: [SR-13.18.63.3-3]
*> portable: unverified
*>---
*> kb/Work PB3567 - a signed numeric literal is refused by an UNSIGNED subject whatever its sign.
*> ISO 1989:2023 13.18.63.3 SR3 - "If a signed numeric literal is specified, the subject of the entry shall be either a
*> signed numeric data item or a numeric-edited data item with a representation of a sign." 8.3.3.3.2 SR2 - "If a sign
*> is used, it shall appear as the leftmost character of the literal. If the literal is unsigned, the literal is
*> nonnegative": a literal written with '+' carries a sign, so it is a signed literal (the rule has no carve-out for
*> a value the unsigned item could hold). U1 and U2 are unsigned numeric items; both literals shall be refused at every
*> edition (COBOL1625). The signed and sign-bearing subjects that accept them are pb3567_value_signed_literal_signed_subject
*> and pb3567_value_signed_literal_numeric_edited_2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3567PLUS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U1 PIC 9(4) VALUE +5.
01 U2 PIC 9(4) VALUE +0.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "U1 [" U1 "] U2 [" U2 "]"
    STOP RUN.
*>--- test
*> id: pb3567_value_signed_literal_numeric_edited_2023
*> rules: [SR-13.18.63.3-3, SR-13.18.63.3-6]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3567 - a numeric-edited item "with a representation of a sign" takes a signed literal (13.18.63.3 SR3),
*> written with either sign. A numeric literal on a numeric-edited item is a COBOL-2023 permission (SR6, Annex E.3.3
*> item 43), so this runs at 2023; the refusal of the same literal on an UNSIGNED subject is
*> pb3567-value-plus-literal-unsigned-subject. The edited images are computed from 13.18.40.5 editing rule 5, Table 8
*> (Results of fixed insertion editing): a fixed '+' insertion shows '+' for a nonnegative value and '-' for a negative one; a fixed '-' insertion shows a
*> space for a nonnegative value and '-' for a negative one; CR shows two spaces for a nonnegative value and CR for a
*> negative one.
*>   P1 PIC +9(4)  VALUE +5   -> [+0005]     P2 PIC +9(4)  VALUE -5 -> [-0005]
*>   M1 PIC -9(4)  VALUE +5   -> [ 0005]     M2 PIC -9(4)  VALUE -5 -> [-0005]
*>   C1 PIC 9(4)CR VALUE +5   -> [0005  ]    C2 PIC 9(4)CR VALUE -5 -> [0005CR]
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3567NEDITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P1 PIC +9(4) VALUE +5.
01 P2 PIC +9(4) VALUE -5.
01 M1 PIC -9(4) VALUE +5.
01 M2 PIC -9(4) VALUE -5.
01 C1 PIC 9(4)CR VALUE +5.
01 C2 PIC 9(4)CR VALUE -5.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "P1=[" P1 "] P2=[" P2 "]"
    DISPLAY "M1=[" M1 "] M2=[" M2 "]"
    DISPLAY "C1=[" C1 "] C2=[" C2 "]"
    GOBACK.
END PROGRAM PB3567NEDITED.
*>--- test
*> id: pb66-value-float-edited-truncation
*> rules: [SR-13.18.63.3-3, SR-13.18.63.3-6]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.63.3 SR6 for the floating-point numeric-edited item (D21/PB66): the floating-point
      *> literal converts per the MOVE rules "such that no truncation of digits or sign is required" - 1.234E+5
      *> has four significant digits for a three-digit significand, 1.0E+10 lies beyond a one-digit exponent
      *> (+9), 1.23E-10 below it, and -1.23E+5 has no sign position in 9.99E+9 (SR3): COBOL1625 for each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66NVT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FE1 PIC 9.99E+9 VALUE 1.234E+5.
       01 FE2 PIC 9.99E+9 VALUE 1.0E+10.
       01 FE3 PIC 9.99E+9 VALUE 1.23E-10.
       01 FE4 PIC 9.99E+9 VALUE -1.23E+5.
       PROCEDURE DIVISION.
           STOP RUN.
