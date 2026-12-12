      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5007-content-validation-below-2002
      *> rules: [FMT-13.18.63.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5007 - the VALUE clause's format 5 (ISO 13.18.63.2,
      *> the content-validation-entry, "[ IS | ARE ] { INVALID | VALID }
      *> [ WHEN condition-1 ]") belongs to the VALIDATE facility, a
      *> COBOL-2002 introduction: 8.9 reserves VALID from 2002, and
      *> COBOL-85 has no such phrase. At --std 85 the level-88 entry is
      *> therefore refused BY NAME, the edition diagnostic COBOL0900
      *> naming its introduction, with no COBOL1708 decline beside it.
      *> It drew a generic COBOL1941 at IS ("'IS' is not a clause of
      *> the data description entry") when the phrase's grammar arm
      *> asked the edition. INVALID is reserved at every edition, so it
      *> has no other reading here; a COBOL-85 symbolic-character named
      *> VALID keeps its VALUE-operand reading (the reservation gate).
      *> From 2002 the entry is built: cases/14.9.50-VALIDATE/
      *> pb5577-validate-content-stage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5007VL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X.
          88 WS-A-OK VALUE "Y" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5242-report-values-85
      *> rules: [FMT-13.18.63.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.22.2 prints the report VALUE clause as `VALUE IS
      *> literal-1`; ISO/IEC 1989:2002 13.16.61.1 Format 4 adds the
      *> VALUES spelling (its SR7: "The words VALUE and VALUES are
      *> equivalent").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242v.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUES ARE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5577-content-entry-false
      *> rules: [FMT-13.18.63.2]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.2 format 5, the content-validation entry:
      *> "{ VALUE | VALUES } { literal-5 [ THROUGH literal-6 ] } ...
      *> [ IN alphabet-name-1 ] [ IS | ARE ] { INVALID | VALID }
      *> [ WHEN condition-1 ]" has no WHEN SET TO FALSE phrase, which is
      *> format 3's alone. An entry that writes both is refused by name,
      *> COBOL9446 (kb/Work PB5577 stage S3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 QTY-OK VALUES 1 THRU 50 FALSE 0 VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb560_condition_value_is_the_value_clause_85
      *> rules: [GR-13.18.63.4-19]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. One leg declares COMP-3, which is no usage of the 1985 USAGE format
      *> (§1985:VI.5.14.2), and COMPUTATIONAL items are laid out as the implementor specifies (§1985:VI.5.14.4 GR4).
      *>
      *> kb/Work PB560 - ONE recipe places a level-88 literal, and the ROUND TRIP proves it. ISO 14.9.39.4 GR6:
      *> "the literal in the VALUE clause associated with condition-name-1 is placed in the conditional variable
      *> according to the rules for the VALUE clause"; 13.18.63.4 GR19: "The characteristics of a condition-name
      *> are implicitly those of its conditional variable"; 8.8.4.5.3 GR3: "the result of the test is true if one
      *> of the values corresponding to condition-name-1 equals the value of its associated conditional variable".
      *> Together those make SET <cond> TO TRUE followed by IF <cond> an IDENTITY, whatever the item's storage
      *> form - which is exactly what the SET emitter's own private literal recipe could not deliver, because it
      *> was a THIRD spelling of rules the VALUE initializer and the condition test already carried.
      *>
      *> This is PB461's golden's 85-legal sibling; the numeric-edited legs live in the 2023 copy, because a
      *> numeric-literal VALUE for a numeric-edited item is a COBOL-2023 introduction (Annex E.3.3 item 43).
      *>
      *> The expected values are COMPUTED FROM THE RULES, not measured:
      *>   A  13.18.63.3 SR2 - a numeric subject takes numeric literals "permissible values within the range
      *>      indicated by the PICTURE clause", so 7 in PIC 9(4) COMP-3 is the value seven, shown through
      *>      A-PK-E PIC ZZZ9 as "   7".
      *>      A-PK is WHOLE-GROUP-ALIASED (WS-A is redefined), so the leaf is stored as its packed BYTE IMAGE
      *>      rather than as a native integer - the shape that used to fail the whole compilation, because the
      *>      SET emitter handed a long to a string field (CS1503) while the VALUE clause on the same item was
      *>      composing bytes. GR19 says the condition-name has the conditional variable's characteristics, and
      *>      the storage form is one of them.
      *>   B  SR4 - an alphanumeric subject takes an alphanumeric literal, stored as written (SR11 NOTE 3).
      *>   C  8.3.3.6.4 GR2 - ALL "AB" is repeated to the variable's 5 character positions then truncated from
      *>      the right: ABABA. The odd width is the leg that tells a repeat-then-truncate from a whole-copy fill.
      *> (The FALSE-phrase arm of the same recipe - 13.18.63.4 GR20 - rides the 2002 copy: the WHEN SET TO
      *> FALSE phrase and SET condition-name TO FALSE are both COBOL-2002 additions.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB560-COND-VALUE-85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A.
          05 A-PK PIC 9(4) COMP-3.
             88 A-SEVEN VALUE 7.
          05 A-TAIL PIC X(2).
       01 WS-A-VIEW REDEFINES WS-A PIC X(5).
       01 WS-B PIC X(4).
          88 B-TEXT VALUE "WXYZ".
       01 WS-C PIC X(5).
          88 C-AB VALUE ALL "AB".
       01  A-PK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           SET A-SEVEN TO TRUE
           MOVE A-PK TO A-PK-E
           DISPLAY "A=[" A-PK-E "]"
           IF A-SEVEN DISPLAY "A-TRUE" ELSE DISPLAY "A-FALSE" END-IF
           SET B-TEXT TO TRUE
           DISPLAY "B=[" WS-B "]"
           IF B-TEXT DISPLAY "B-TRUE" ELSE DISPLAY "B-FALSE" END-IF
           SET C-AB TO TRUE
           DISPLAY "C=[" WS-C "]"
           IF C-AB DISPLAY "C-TRUE" ELSE DISPLAY "C-FALSE" END-IF
           EXIT PROGRAM.
       END PROGRAM PB560-COND-VALUE-85.
      *>--- test
      *> id: pb4305-value-in-linkage-at-85
      *> rules: [GR-13.18.63.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_value_in_linkage_2002. COBOL-85 allowed no data-item
      *>   VALUE clause in the linkage section (2002 Annex F.2 item
      *>   145). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NVL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X VALUE "A".
       PROCEDURE DIVISION USING L.
       MAIN-P.
           EXIT PROGRAM.
      *>--- test
      *> id: pb4305_value_in_linkage_2002
      *> rules: [GR-13.18.63.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 13.18.63.4 GR3: "In the linkage section,
      *>   VALUE clauses take effect only during the execution of an
      *>   explicit or implicit INITIALIZE statement" (2002 Annex F.2
      *>   item 145). L is passed "Q", so its VALUE "A" does not show.
      *>   Expected: "Q". It fails if the VALUE clause is refused or
      *>   overwrites the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305VL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB4305VS" USING W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305VS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X VALUE "A".
       PROCEDURE DIVISION USING L.
       MAIN-S.
           DISPLAY L
           GOBACK.
       END PROGRAM PB4305VS.
       END PROGRAM PB4305VL.
      *>--- test
      *> id: pb5072-value-under-external-record-at-85
      *> rules: [GR-13.18.63.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5072 - the edition half of
      *>   pb5072_value_under_external_record_2002. 1985 VI.5.15.3 SR4:
      *>   "The VALUE clause must not be specified in any entry which is
      *>   part of the description or redefinition of an external data
      *>   record." EXT-FLD is part of EXT-REC; the level-88 VALUE is
      *>   the condition-name entry the rule admits. Expected: COBOL0900
      *>   at 85, at the VALUE of EXT-FLD only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5072NVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-FLD PIC X(4) VALUE "ABCD".
           05  EXT-FLG PIC 9.
               88  EXT-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO EXT-FLD
           MOVE 1 TO EXT-FLG
           DISPLAY EXT-FLD
           IF EXT-ON DISPLAY "ON" END-IF
           STOP RUN.
      *>--- test
      *> id: pb5072_value_under_external_record_2002
      *> rules: [GR-13.18.63.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5072 - ISO/IEC 1989:2002 Annex F.2 item 145: the
      *>   data-item format of the VALUE clause "may be specified ... for
      *>   items described with the EXTERNAL clause"; an entry
      *>   subordinate to the external record is one. The MOVE then sets
      *>   the field and the flag. Expected: "WXYZ" then "ON". It fails
      *>   if the VALUE on the subordinate entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5072VE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
           05  EXT-FLD PIC X(4) VALUE "ABCD".
           05  EXT-FLG PIC 9.
               88  EXT-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO EXT-FLD
           MOVE 1 TO EXT-FLG
           DISPLAY EXT-FLD
           IF EXT-ON DISPLAY "ON" END-IF
           GOBACK.
       END PROGRAM PB5072VE.
      *>--- test
      *> id: pb184_group_value_area
      *> rules: [GR-13.18.63.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184GVA.
      *> ISO 13.18.63.4 GR5 - "If a VALUE clause is specified in a data
      *> description entry of a group item, the group AREA is
      *> initialized without consideration for the individual
      *> elementary or group items contained within this group."  THE
      *> LITERAL'S CHARACTERS ARE DEPOSITED POSITIONALLY ACROSS THE
      *> GROUP'S STORAGE AND EACH SUBORDINATE IS THEN WHATEVER ITS OWN
      *> DESCRIPTION MAKES OF THE CHARACTERS UNDER IT.  GR7 ALIGNS THE
      *> LITERAL PER 14.6.8 (LEFT-JUSTIFIED, SPACE FILL, NO EDITING).
      *>
      *> THIS IS THE CONFORMING HALF OF kb/Work PB184.  ITS NOTE
      *> MEASURED `01 GV VALUE "40537". 05 GB PIC 9 COMP-5 OCCURS 5.`
      *> LEAVING EVERY OCCURRENCE ZERO AND READ THAT AS A GR5
      *> DISTRIBUTION GAP OVER BYTE-FORM LEAVES.  13.18.63.3 SR14
      *> REFUTES THE PREMISE - A COMP-5 LEAF UNDER AN ALPHANUMERIC
      *> GROUP ITEM CARRYING A VALUE IS NOT USAGE DISPLAY, SO THAT
      *> PROGRAM IS NOT CONFORMING (COBOL1702, THE THREE
      *> pb184-group-value-* NEGATIVE FIXTURES).  WHAT GR5 GOVERNS IS
      *> THE POPULATION SR14 ADMITS, WHERE EVERY SUBORDINATE IS USAGE
      *> DISPLAY AND THE CHARACTER IMAGE IS THE BYTE IMAGE - AND THAT
      *> IS WHAT THIS PROGRAM PINS, IN BOTH INITIALIZER LANES.
      *>
      *> LANE 1 (S*) - THE TYPED-NATIVE RECORD-STRUCT LANE: NO ALIAS,
      *>   SO GroupValueSlicer DISTRIBUTES THE AREA INTO THE FIELDS.
      *> LANE 2 (C*) - THE CHARACTER-IMAGE LANE: THE REDEFINES MAKES
      *>   THE GROUP A TIER-B CLASS WHOSE BACKING IS SEEDED BY
      *>   GroupImageCodec.ImageInitOf - THE ONE SEEDER SINCE PB164 FOR
      *>   EVERY TIER-B / EXTERNAL / BASED / OO BACKING.  THAT SEEDER
      *>   WALKED STRAIGHT PAST THE GROUP'S OWN VALUE INTO THE MEMBERS,
      *>   SO C4 MEASURED [  ][  ][    ] ON 99bc08c8 WHILE ITS
      *>   UNALIASED TWIN GAVE [AB][CD] - THE WHOLE VALUE LOST TO
      *>   NOTHING BUT THE PRESENCE OF AN ALIAS.  13.18.63.3 SR12 BARS
      *>   A VALUE IN THE REDEFINING ENTRY, NEVER IN THE REDEFINED ONE,
      *>   SO CT IS CONFORMING SOURCE.  READ AT BYTE LEVEL THROUGH THE
      *>   X VIEW WITH FUNCTION ORD (15.70), NEVER A SELF-INVERSE ROUND
      *>   TRIP, SO THE CLAIM IS ABOUT STORAGE AND NOT A RENDERING.
      *>
      *> THE FIGURATIVE ARM (SZ/SQ/CZ) WAS THE THIRD DEFECT THE SWEEP
      *> FOUND: SR13 ADMITS "a figurative constant that is permitted in
      *> a MOVE statement to a receiving item of that category", AND
      *> 8.3.3.6.4 GR2 MAKES IT ONE CHARACTER REPEATED TO THE
      *> RECEIVER'S SIZE - SO SZ IS FOUR '0' CHARACTERS.  IT MEASURED
      *> FOUR SPACES: THE AREA RULE HANDLED QUOTED AND ALL-LITERAL
      *> OPERANDS AND DROPPED FIGURATIVE WORDS TO THE MEMBER-WISE
      *> DEFAULT.  ALL THREE FORMS NOW COME FROM ONE RULE
      *> (GroupValueSlicer.AreaOf), RIDDEN BY BOTH LANES.
      *> GR2 IS THE RULE FOR ALL THREE OPERAND FORMS BECAUSE IT IS THE
      *> BRANCH FOR "the length of the string is specified in the rules
      *> for the context", IT NAMES THE VALUE CLAUSE, AND IT CARRIES
      *> BOTH THE REPEAT AND THE TRUNCATE-FROM-THE-RIGHT.  GR3 IS THE
      *> COMPLEMENTARY BRANCH - THE LENGTH *NOT* SPECIFIED - AND ITS
      *> SUB-RULE a IS SCOPED TO A CONCATENATION EXPRESSION; NEITHER
      *> GOVERNS HERE, SINCE 13.18.63.4 GR5 MAKES THE GROUP AREA THE
      *> RECEIVING FIELD AND SO SPECIFIES THE LENGTH.  THE FILL
      *> CHARACTER ITSELF IS GR1'S, WITH THE PER-FORMAT GR4-GR8
      *> IDENTITIES ('0', SPACE, '"').
      *>
      *> S5 / CL / CQ CLOSE THE OPERAND-FORM x LANE MATRIX: THE `ALL
      *>   <figurative-word>` SPELLING WAS PINNED BY NEITHER LANE, AND
      *>   `ALL "literal"` ONLY BY THE SLICER (SL).
      *> TV IS THE POSITIVE CONTROL FOR THE SCREEN'S WIDENED SUBJECT
      *>   SET.  13.18.57.4 GR3 MAKES A REFERENCE-SITE VALUE THE INITIAL
      *>   VALUE OF THE SUBJECT, AND COBOL1702 NOW WALKS THE COMPOSED
      *>   FOREST TO SEE IT (negative/pb184-group-value-type-reference).
      *>   AN ALL-DISPLAY TEMPLATE IS THE LEGAL HALF: SR14 IS SATISFIED,
      *>   SO GR5 MUST DEPOSIT THE AREA ACROSS THE CLONED MEMBERS AND
      *>   THE SCREEN MUST STAY SILENT.  A WIDENED SCREEN THAT ALSO
      *>   OVER-REJECTED WOULD PASS EVERY NEGATIVE FIXTURE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SA VALUE "40537".
          05 SDX PIC 9 OCCURS 5.
       01 SZ VALUE ZEROS.
          05 SZ1 PIC X(2).
          05 SZ2 PIC X(2).
       01 SQ VALUE QUOTES.
          05 SQ1 PIC X(4).
       01 SL VALUE ALL "-".
          05 SL1 PIC X(2).
          05 SL2 PIC X(2).
       01 S5 VALUE ALL ZEROS.
          05 S51 PIC X(2).
          05 S52 PIC X(2).
       01 TD IS TYPEDEF.
          05 TD1 PIC X(2).
          05 TD2 PIC X(2).
       01 TV TYPE TD VALUE "WXYZ".
       01 CA VALUE "40537".
          05 CDX PIC 9 OCCURS 5.
       01 RA REDEFINES CA PIC X(5).
       01 CZ VALUE ZEROS.
          05 CZ1 PIC X(2).
          05 CZ2 PIC X(2).
       01 RZ REDEFINES CZ PIC X(4).
       01 CT VALUE "ABCD".
          05 CT1 PIC X(2).
          05 CT2 PIC X(2).
       01 RT REDEFINES CT PIC X(4).
      *> A SHORT LITERAL: GR7 / 14.6.8 SPACE-FILLS THE REST OF THE
      *> AREA, IT DOES NOT LEAVE THE TAIL MEMBER AT ITS OWN DEFAULT.
       01 CS VALUE "AB".
          05 CS1 PIC X(2).
          05 CS2 PIC X(2).
       01 RS REDEFINES CS PIC X(4).
       01 CL VALUE ALL "-".
          05 CL1 PIC X(2).
          05 CL2 PIC X(2).
       01 RL REDEFINES CL PIC X(4).
       01 CQ VALUE ALL ZEROS.
          05 CQ1 PIC X(2).
          05 CQ2 PIC X(2).
       01 RQ REDEFINES CQ PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "S1=" SDX(1) SDX(2) SDX(3) SDX(4) SDX(5)
           DISPLAY "S2=[" SZ1 "][" SZ2 "]"
           DISPLAY "S3=[" SQ1 "]"
           DISPLAY "S4=[" SL1 "][" SL2 "]"
           DISPLAY "C1=" CDX(1) CDX(2) CDX(3) CDX(4) CDX(5)
           DISPLAY "C2=" FUNCTION ORD(RA(1:1)) " " FUNCTION ORD(RA(2:1))
               " " FUNCTION ORD(RA(3:1)) " " FUNCTION ORD(RA(4:1))
               " " FUNCTION ORD(RA(5:1))
           DISPLAY "C3=[" CZ1 "][" CZ2 "][" RZ "]"
           DISPLAY "C4=[" CT1 "][" CT2 "][" RT "]"
           DISPLAY "C5=" FUNCTION ORD(RT(1:1)) " " FUNCTION ORD(RT(4:1))
           DISPLAY "C6=[" CS1 "][" CS2 "][" RS "]"
           DISPLAY "S5=[" S51 "][" S52 "]"
           DISPLAY "C7=[" CL1 "][" CL2 "][" RL "]"
           DISPLAY "C8=[" CQ1 "][" CQ2 "][" RQ "]"
           DISPLAY "TV=[" TD1 OF TV "][" TD2 OF TV "]"
           GOBACK.
       END PROGRAM PB184GVA.
      *>--- test
      *> id: pb5851_group_value_over_redefines
      *> rules: [GR-13.18.63.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5851GV.
      *> ISO 13.18.63.4 GR5 - "If a VALUE clause is specified in a data
      *> description entry of a group item, the group area is
      *> initialized without consideration for the individual
      *> elementary or group items contained within this group."
      *> kb/Work PB5851: A REDEFINES ANYWHERE UNDER THE GROUP LOST THE
      *> WHOLE VALUE AT EVERY EDITION. THE RECORD-STRUCT LANE TOOK THE
      *> MEMBER-WISE DEFAULT WHENEVER THE SUBTREE HELD A SHARED-STORAGE
      *> MEMBER, AND A CLASS ROOTED AT A MEMBER SEEDED ITS BACKING FROM
      *> THE MEMBER'S OWN (VALUE-LESS) DESCRIPTION. 13.18.63.3 SR12
      *> BARS A VALUE IN A REDEFINING ENTRY OR ONE SUBORDINATE TO IT,
      *> NEVER IN THE GROUP THAT CONTAINS THE PAIR, SO EVERY GROUP HERE
      *> IS CONFORMING. EACH MEMBER IS WHAT ITS OWN DESCRIPTION MAKES
      *> OF THE AREA'S POSITIONS UNDER IT; A REDEFINING MEMBER READS
      *> ITS TARGET'S POSITIONS (13.18.44.4 GR1).
      *>
      *> GT - A FORMAT 2 GROUP VALUE: EVERY OCCURRENCE'S AREA (GR12).
      *> NG - A NATIONAL GROUP (13.18.29.4 GR2b): NATIONAL POSITIONS,
      *>   WITH A NATIONAL NUMERIC REDEFINER (13.18.29.3 SR3).
      *> NH - THE CLASS ROOTED AT THE NATIONAL VALUE GROUP: READ AT
      *>   BYTE LEVEL THROUGH THE X VIEW WITH FUNCTION ORD, EACH
      *>   NATIONAL CHARACTER BEING TWO BYTES (DOC-A.1, D-N1).
      *> BG - A BIT GROUP (13.18.29.4 GR1b): BOOLEAN POSITIONS.
      *> GL - THE SAME IN LOCAL-STORAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 VALUE "ABCDEF".
          05 A1 PIC X(4).
          05 B1 REDEFINES A1 PIC X(4).
          05 C1 PIC X(2).
       01 G2 VALUE "12CD34".
          05 H2.
             10 A2 PIC X(2).
             10 N2 REDEFINES A2 PIC 99.
          05 C2 PIC X(2).
          05 D2 PIC 99.
       01 G3 VALUE "PQRSTU".
          05 H3.
             10 H31 PIC X(2).
             10 H32 PIC X(2).
          05 R3 REDEFINES H3 PIC X(4).
          05 C3 PIC X(2).
       01 GT.
          05 GTE OCCURS 2 VALUE "12YZ" FROM (1) TO (2).
             10 TA PIC X(2).
             10 TN REDEFINES TA PIC 99.
             10 TC PIC X(2).
       01 NG GROUP-USAGE NATIONAL VALUE N"12MN".
          05 NA PIC N(2).
          05 NN REDEFINES NA PIC 99 USAGE NATIONAL.
          05 NC PIC N(2).
       01 NH GROUP-USAGE NATIONAL VALUE N"KL".
          05 NH1 PIC N.
          05 NH2 PIC N.
       01 NR REDEFINES NH PIC X(4).
       01 BG GROUP-USAGE BIT VALUE B"101101".
          05 B01 PIC 1(2).
          05 B02 REDEFINES B01 PIC 1(1).
          05 B03 PIC 1(4).
       LOCAL-STORAGE SECTION.
       01 GL VALUE "1234EF".
          05 LN PIC 9(4).
          05 LX REDEFINES LN PIC X(4).
          05 LC PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "G1=[" G1 "][" B1 "][" C1 "]"
           DISPLAY "G2=[" G2 "][" N2 "][" C2 "][" D2 "]"
           DISPLAY "G3=[" H31 "][" H32 "][" R3 "][" C3 "]"
           DISPLAY "GT=[" GT "][" TN (2) "][" TC (2) "]"
           DISPLAY "NG=[" NA "][" NN "][" NC "]"
           DISPLAY "NH=[" NH1 "][" NH2 "]"
           DISPLAY "NR=" FUNCTION ORD(NR(1:1)) " " FUNCTION ORD(NR(2:1))
               " " FUNCTION ORD(NR(3:1)) " " FUNCTION ORD(NR(4:1))
           DISPLAY "BG=[" B01 "][" B02 "][" B03 "]"
           DISPLAY "GL=[" LN "][" LX "][" LC "]"
           GOBACK.
       END PROGRAM PB5851GV.
      *>--- test
      *> id: pb207_group_value_area_85
      *> rules: [GR-13.18.63.4-5, 1985-SR-II.4.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB207 - the COBOL-85 EDITION LEG of the 13.18.63.4 GR5 group-VALUE area rule.
      *> GR5 - "If a VALUE clause is specified in a data description entry of a group item, the group area is
      *> initialized without consideration for the individual elementary or group items contained within this
      *> group" - is edition-invariant, but its two 2002+ pins cannot witness it at 85: pb184_group_value_area
      *> writes TYPEDEF / TYPE and pb207_bit_group_value writes GROUP-USAGE, both COBOL-2002 introductions.
      *> This file is the 85 witness, in constructs COBOL-85 already had.
      *> EXPECTED VALUES, COMPUTED FROM THE SPEC BEFORE THE CONFIRMING RUN.  GA is an alphanumeric group item
      *> (13.18.29.4 GR3), so 13.18.63.4 GR7 sends the literal through 14.6.8.5 - "aligned at the leftmost character
      *> position in the data item with space fill or truncation to the right":
      *>   GA  area "ABCD" (exactly 4)     -> P1=AB  P2=CD
      *>   GB  figurative ZEROS            -> 8.3.3.6.4 GR2 repeats the one character to the area width and
      *>                                      GR4 gives it as the character '0' -> "0000", Q1=00 Q2=00
      *>   GC  area "AB" into 4 positions  -> "AB  " (14.6.8.5 SPACE fill), R1=AB R2=two spaces
      *> Every subordinate is usage DISPLAY, which is what 13.18.63.3 SR14 requires of an alphanumeric group
      *> item carrying a VALUE; the complement is pinned by negative/pb184-group-value-non-display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB207G85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA VALUE "ABCD".
          05 P1 PIC X(2).
          05 P2 PIC X(2).
       01 GB VALUE ZEROS.
          05 Q1 PIC X(2).
          05 Q2 PIC X(2).
       01 GC VALUE "AB".
          05 R1 PIC X(2).
          05 R2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A1=[" GA "] [" P1 "][" P2 "]".
           DISPLAY "A2=[" GB "] [" Q1 "][" Q2 "]".
           DISPLAY "A3=[" GC "] [" R1 "][" R2 "]".
           EXIT PROGRAM.
       END PROGRAM PB207G85.
      *>--- test
      *> id: pb577_odo_value_initial_state
      *> rules: [GR-13.18.63.4-6, GR-13.18.63.4-9, 1985-GR-VI.5.15.6-6]
      *> accept: [85]
      *>---
      *> kb/Work PB577 — ISO 13.18.63.4 GR6 and GR9 at the INITIAL-STATE occasion (GR4c first bullet), which is
      *> the only occasion COBOL-85 has for them: the TO VALUE phrase of INITIALIZE is COBOL-2002 (the sibling
      *> golden conformance:cases/13.18.63-VALUE/pb577_odo_value_initialize carries GR4c's second bullet). No spec-derived test
      *> covered either rule's ODO population, and conformance:cases/13.18.63-VALUE/table_value_occurs covers only the FIRST of
      *> GR9's two named arms. Every expected value below is derived from the rules, not measured:
      *>   GR6 "the initialization of the associated data item behaves as if the value of the data item referenced
      *>   by the DEPENDING phrase ... is set to the maximum number of occurrences as specified by that OCCURS
      *>   clause", over its own three association cases:
      *>     G6B  case b, "an occurs-depending table" - T1 carries the VALUE; the maximum is 5, so occurrences 1,
      *>          3 and 5 all hold "AB" even though N1's VALUE is 2.
      *>     G6C  case c, "a data item that is subordinate to an occurs-depending table" - A2/B2 carry the VALUEs;
      *>          maximum 5 again, so A2(5)=CD and B2(5)=4 with N2's VALUE at 1.
      *>     G6A  case a, "a group data item that contains an occurs-depending table" - GR5 initializes the group
      *>          AREA "without consideration for the individual elementary or group items contained within this
      *>          group", and GR6 computes that area over the MAXIMUM: 5 x PIC X(2) = 10 character positions, so
      *>          the 10-character literal lands as AB CD EF GH IJ and T3(1)=AB, T3(5)=IJ.
      *>     G6O  GR6's last sentence, "If a VALUE clause is associated with the data item referenced by a
      *>          DEPENDING phrase, that value is considered to be placed in the data item AFTER the
      *>          occurs-depending table is initialized" - N4 is inside the group and holds its OWN VALUE 2 while
      *>          the table beside it carries the maximum-count seeding, which is only consistent with that order.
      *>   GR9 "A VALUE clause specified in a data description entry that CONTAINS an OCCURS clause or in an entry
      *>   that is SUBORDINATE to an OCCURS clause causes EVERY occurrence of the associated data item to be
      *>   assigned the specified value" - both named arms:
      *>     G91  arm 1, the entry contains the OCCURS clause: E9(1) = E9(3) = ABC.
      *>     G92  arm 2, the entry is subordinate to one: A9(3)=XY and B9(3)=7 - the arm table_value_occurs never
      *>          reaches, because all three of its elements carry their own OCCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB577OIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 2.
       01 S1.
          05 T1 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N1 VALUE "AB".
       01 N2 PIC 9 VALUE 1.
       01 S2.
          05 T2 OCCURS 1 TO 5 DEPENDING ON N2.
             10 A2 PIC X(2) VALUE "CD".
             10 B2 PIC 9 VALUE 4.
       01 N3 PIC 9 VALUE 2.
       01 S3 VALUE "ABCDEFGHIJ".
          05 T3 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N3.
       01 S4.
          05 N4 PIC 9 VALUE 2.
          05 T4 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N4 VALUE "EF".
       01 R9.
          05 E9 PIC X(3) OCCURS 3 VALUE "ABC".
          05 G9 OCCURS 3.
             10 A9 PIC X(2) VALUE "XY".
             10 B9 PIC 9 VALUE 7.
       01  N4-E PIC X.
       01  B2-E1 PIC X.
       01  B2-E2 PIC X.
       01  B9-E1 PIC X.
       01  B9-E2 PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE N4 TO N4-E
           DISPLAY "G6O N4=" N4-E.
           MOVE 5 TO N1.
           MOVE 5 TO N2.
           MOVE 5 TO N3.
           MOVE 5 TO N4.
           DISPLAY "G6B 1=[" T1(1) "] 3=[" T1(3) "] 5=[" T1(5) "]".
           MOVE B2 (1) TO B2-E1
           MOVE B2 (5) TO B2-E2
           DISPLAY "G6C 1=[" A2(1) B2-E1 "] 5=[" A2(5) B2-E2 "]".
           DISPLAY "G6A 1=[" T3(1) "] 5=[" T3(5) "]".
           DISPLAY "G6O 1=[" T4(1) "] 5=[" T4(5) "]".
           DISPLAY "G91 1=[" E9(1) "] 3=[" E9(3) "]".
           MOVE B9 (1) TO B9-E1
           MOVE B9 (3) TO B9-E2
           DISPLAY "G92 1=[" A9(1) B9-E1 "] 3=[" A9(3) B9-E2 "]".
           EXIT PROGRAM.
       END PROGRAM PB577OIS.
