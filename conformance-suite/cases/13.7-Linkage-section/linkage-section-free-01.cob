*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1252-linkage-entry-using-phrase
*> rules: [FMT-13.7.2]
*> portable: unverified
*>---
      *> kb/Work PB1252 - ISO 13.7.2 general format: LINKAGE SECTION. followed by 77-level-description-entry,
      *> constant-entry, record-description-entry or type-declaration-entry, and nothing else.
      *> cite.py: OK 13.7.2 (General format) "type-declaration-entry". No edition defines a linkage entry with a
      *> USING phrase; the grammar used to parse one at 2002+ and every binder dropped it, so this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1252LKUSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 12.
       LINKAGE SECTION.
       01 L-X USING BY VALUE W-A PIC 9(4).
       PROCEDURE DIVISION.
           DISPLAY "A=" W-A.
           STOP RUN.
*>--- test
*> id: pb1252_linkage_section_four_entry_kinds
*> rules: [FMT-13.7.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1252 - ISO 13.7.2 general format: LINKAGE SECTION. [ { 77-level-description-entry |
      *> constant-entry | record-description-entry | type-declaration-entry } ... ] - any number, any order.
      *> cite.py: OK 13.7.2 (General format) "type-declaration-entry". The constant and type-declaration entries are
      *> COBOL-2002 (13.10, 13.18.58), so 2002 is the introducing edition of the four-kind format.
      *> Expected: the callee adds the constant 7 to the 77-level formal (12 + 7 = 19, PIC 9(3) -> 019) and moves
      *> WORLD into the record typed by the linkage TYPEDEF; both formals are BY REFERENCE (14.2.3), so the caller
      *> sees A=019 B=WORLD. A second, empty linkage section (the caller's) is the zero-entry case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1252MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC 9(3) VALUE 12.
       01 B.
          05 B-X PIC X(5) VALUE "HELLO".
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "W1020HPB1252SUB" USING A B.
           DISPLAY "A=" A " B=" B.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1252SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       77 L-A PIC 9(3).
       01 L-K CONSTANT AS 7.
       01 L-T TYPEDEF.
          05 L-T-X PIC X(5).
       01 L-B TYPE L-T.
       PROCEDURE DIVISION USING L-A L-B.
       SUB-PARA.
           ADD L-K TO L-A.
           MOVE "WORLD" TO L-T-X OF L-B.
           GOBACK.
       END PROGRAM W1020HPB1252SUB.
       END PROGRAM W1020HPB1252MAIN.
*>--- test
*> id: pb2087_by_reference_area_formals
*> rules: [GR-13.7.4-3]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB2087 - ISO 1989:2023 14.2.3 GR8: "If the argument is
      *> passed by reference, the activated runtime element operates as if
      *> the formal parameter occupies the same storage area as the
      *> argument" - the COBOL 2002 surfaces of the one rule:
      *>  - a RECURSIVE activating element re-entered while the activated
      *>    one is active reads its own record, already updated (callback);
      *>  - an OMITTED argument leaves the other formals aliased;
      *>  - a user-defined function's two group formals over one argument;
      *>  - ADDRESS OF the formal IS the argument's address (8.4.3.11.4 GR1);
      *>  - a strongly-typed group with a POINTER leaf crosses whole, its
      *>    managed slot included (the CALL lane refused it before);
      *>  - a RECURSIVE program's WORKING-STORAGE record held in a static
      *>    cell is seeded with its VALUE image (it used to fail its type
      *>    initializer).
      *> kb/Work PB2103 - 12.3.8.3 SR14: P2087OM is defined AFTER the REPOSITORY
      *> paragraph that names it, so no definition was "specified previously"; the program prototype
      *> definitions ahead of every unit (10.6.2 SR1) supply 12.3.8.4 GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087OM IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-1.
          05 H1 PIC 9.
          05 H2 PIC X(3).
       01 LK-2.
          05 H3 PIC X(4).
       01 LK-3.
          05 H4 PIC X(4).
       PROCEDURE DIVISION USING LK-1 OPTIONAL LK-2 LK-3.
       END PROGRAM P2087OM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P2087FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF-1.
          05 Q1 PIC 9.
          05 Q2 PIC X(3).
       01 LF-2.
          05 Q3 PIC 9.
          05 Q4 PIC X(3).
       01 LF-R PIC X(4).
       PROCEDURE DIVISION USING LF-1 LF-2 RETURNING LF-R.
           MOVE 5 TO Q1
           MOVE LF-2 TO LF-R
           GOBACK.
       END FUNCTION P2087FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087M02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P2087FN
           PROGRAM P2087OM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT TYPEDEF STRONG GLOBAL.
          05 PP USAGE POINTER.
          05 PX PIC X(2).
       01 WS-REC.
          05 F1 PIC 9.
          05 F2 PIC X(3).
       01 MD1 PIC 9 VALUE 1.
       01 PREC TYPE PT.
       01 TARGET PIC X(4) VALUE "TGT!".
       01 R PIC X(4).
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           CALL "P2087RC" USING BY CONTENT MD1
           MOVE "2ABC" TO WS-REC
           CALL "P2087OM" AS P2087OM USING WS-REC OMITTED WS-REC
           DISPLAY "OM AFTER " WS-REC
           MOVE "4ABC" TO WS-REC
           MOVE FUNCTION P2087FN (WS-REC WS-REC) TO R
           DISPLAY "FN RESULT " R " AFTER " WS-REC
           SET PTR TO ADDRESS OF WS-REC
           CALL "P2087AD" USING WS-REC BY CONTENT PTR
           SET PP OF PREC TO ADDRESS OF TARGET
           MOVE "PX" TO PX OF PREC
           CALL "P2087PT" AS NESTED USING PREC
           DISPLAY "PT AFTER " PX OF PREC
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC X(4) BASED.
       LINKAGE SECTION.
       01 LP TYPE PT.
       PROCEDURE DIVISION USING LP.
           SET ADDRESS OF Q TO PP OF LP
           DISPLAY "PT POINTER LEAF ADDRESSES " Q
           MOVE "QQ" TO PX OF LP
           GOBACK.
       END PROGRAM P2087PT.
       END PROGRAM P2087M02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087RC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MREC.
          05 M1 PIC 9 VALUE 1.
          05 M2 PIC X(3) VALUE "ABC".
       LINKAGE SECTION.
       01 MODE-ARG PIC 9.
       PROCEDURE DIVISION USING MODE-ARG.
           IF MODE-ARG = 1
              DISPLAY "RC INITIAL " MREC
              CALL "P2087CB" USING MREC
              DISPLAY "RC AFTER " MREC
           ELSE
              DISPLAY "RC CALLBACK SEES " MREC
           END-IF
           GOBACK.
       END PROGRAM P2087RC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MD2 PIC 9 VALUE 2.
       LINKAGE SECTION.
       01 LK.
          05 L1 PIC 9.
          05 L2 PIC X(3).
       PROCEDURE DIVISION USING LK.
           MOVE 7 TO L1
           MOVE "DEF" TO L2
           CALL "P2087RC" USING BY CONTENT MD2
           GOBACK.
       END PROGRAM P2087CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087OM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-1.
          05 H1 PIC 9.
          05 H2 PIC X(3).
       01 LK-2.
          05 H3 PIC X(4).
       01 LK-3.
          05 H4 PIC X(4).
       PROCEDURE DIVISION USING LK-1 OPTIONAL LK-2 LK-3.
           IF LK-2 IS OMITTED
              DISPLAY "OM LK-2 OMITTED"
           END-IF
           MOVE 6 TO H1
           DISPLAY "OM LK-3 " LK-3
           GOBACK.
       END PROGRAM P2087OM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2087AD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LY.
          05 Y1 PIC X(4).
       01 LPT USAGE POINTER.
       PROCEDURE DIVISION USING LY LPT.
           IF ADDRESS OF LY = LPT
              DISPLAY "AD SAME ADDRESS"
           ELSE
              DISPLAY "AD DIFFERENT ADDRESS"
           END-IF
           GOBACK.
       END PROGRAM P2087AD.
*>--- test
*> id: oo_method_redefines_linkage
*> rules: [GR-13.7.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:11.7 / §2023:13.18.44 / §2023:14.2.3 GR8 — a Tier-B REDEFINES canonical (NUM 9(4), redefined by NCHARS X(4))
      *> used as a method BY REFERENCE USING formal (M2-OO-1h review A/D). Its storage IS the string backing, so
      *> the copy-out must write that back to the caller. Driver ARG=1234; the method mutates NCHARS→"0042"; on
      *> return ARG must reflect it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOLNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AGG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE AGG.
       01 ARG PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE AGG "NEW" RETURNING A.
           INVOKE A "DOIT" USING ARG.
           DISPLAY "ARG=" ARG.
           GOBACK.
       END PROGRAM OOLNK.

       IDENTIFICATION DIVISION.
       CLASS-ID. AGG INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DOIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NUM PIC 9(4).
       01 NCHARS REDEFINES NUM PIC X(4).
       PROCEDURE DIVISION USING NUM.
       MAIN.
           DISPLAY "NUM=" NUM.
           DISPLAY "NC=" NCHARS.
           MOVE "0042" TO NCHARS.
           GOBACK.
       END METHOD DOIT.
       END OBJECT.
       END CLASS AGG.
*>--- test
*> id: pb576_float_value_occasions
*> rules: [GR-13.7.4-5, GR-13.18.63.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB576 — ISO 13.18.63.4 GR1, "If the usage of the subject of the entry is float-short, float-long
      *> or float-extended, the actual value given to the item is an approximation of the arithmetic value of the
      *> literal", ON EVERY OCCASION A VALUE CLAUSE TAKES EFFECT. Until kb/Work PB420 (commit 2a9832f4b) the
      *> INITIALIZE emitter staged every non-ZERO sender into a floating-point receiver LOUD, so GR1's value could
      *> be given on GR4c's FIRST bullet and on no other path: GR3 (linkage), GR4a (external), GR4b (based, under
      *> ALLOCATE) and GR4c's second bullet (any INITIALIZE) all aborted at run time. No spec-derived test targeted
      *> GR1 at all. This golden asserts through COMPARISON rather than through a rendering, so nothing here
      *> depends on how a float is DISPLAYed:
      *>   L1 the initial-state occasion (GR4c first bullet). WA is compared against WS-C, which took the SAME
      *>      literal through a MOVE - 14.9.25 gives a MOVE of literal-1 into a float-long receiver the same
      *>      approximation GR1 gives the VALUE clause, so SAME is the rule's own assertion. The second line is
      *>      the other half of "approximation": if the item held the EXACT arithmetic value of 0.1 then 0.1*3
      *>      would be exactly 0.3; it holds binary64's nearest neighbour, so the product is not, and APPROX is
      *>      what GR1 licenses. Together the two lines pin the value from both sides.
      *>   L2 GR4c's SECOND bullet, "during the execution of an INITIALIZE statement".
      *>   L3 GR4b, "for based items and their subordinate items, during the execution of an ALLOCATE or an
      *>      explicit or implicit INITIALIZE statement" - here the ALLOCATE ... INITIALIZED form.
      *>   L5 GR4a, "for external items, during the execution of an INITIALIZE statement".
      *>   L4 GR3, "In the linkage section, VALUE clauses take effect ONLY during the execution of an explicit or
      *>      implicit INITIALIZE statement." PRE-NE is the "only" half: on entry LA holds the 9.0 the caller left
      *>      in the argument, NOT the VALUE clause's 0.1. SAME is the operative half, after the INITIALIZE.
      *> FLOAT-LONG is COBOL-2002 (13.18.60.2); the edition floor for the TO VALUE vehicle is already witnessed by
      *> conformance:cases/14.9.20-INITIALIZE/pb420-initialize-float-to-value-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB576FLV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WA FLOAT-LONG VALUE 0.1.
       01 WS-C FLOAT-LONG.
       01 WS-3 FLOAT-LONG.
       01 EX-G EXTERNAL.
          05 EA FLOAT-LONG VALUE 0.1.
       01 BS-G BASED.
          05 BA FLOAT-LONG VALUE 0.1.
       PROCEDURE DIVISION.
           MOVE 0.1 TO WS-C
           IF WA = WS-C DISPLAY "L1 INIT  SAME" ELSE DISPLAY "L1 INIT  NE" END-IF
           COMPUTE WS-3 = WA * 3
           IF WS-3 = 0.3 DISPLAY "L1 INIT  EXACT" ELSE DISPLAY "L1 INIT  APPROX" END-IF
           MOVE 9.0 TO WA
           INITIALIZE WS-G ALL TO VALUE
           IF WA = WS-C DISPLAY "L2 TOVAL SAME" ELSE DISPLAY "L2 TOVAL NE" END-IF
           ALLOCATE BS-G INITIALIZED
           IF BA = WS-C DISPLAY "L3 BASED SAME" ELSE DISPLAY "L3 BASED NE" END-IF
           MOVE 9.0 TO EA
           INITIALIZE EX-G ALL TO VALUE
           IF EA = WS-C DISPLAY "L5 EXTRN SAME" ELSE DISPLAY "L5 EXTRN NE" END-IF
           MOVE 9.0 TO WA
           CALL "PB576FLS" USING WS-G
           GOBACK.
       END PROGRAM PB576FLV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB576FLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SC FLOAT-LONG.
       LINKAGE SECTION.
       01 LK-G.
          05 LA FLOAT-LONG VALUE 0.1.
       PROCEDURE DIVISION USING LK-G.
           MOVE 0.1 TO SC
           IF LA = SC DISPLAY "L4 LINK  PRE-SAME" ELSE DISPLAY "L4 LINK  PRE-NE" END-IF
           INITIALIZE LK-G ALL TO VALUE
           IF LA = SC DISPLAY "L4 LINK  SAME" ELSE DISPLAY "L4 LINK  NE" END-IF
           GOBACK.
       END PROGRAM PB576FLS.
*>--- test
*> id: pb499_table_value_linkage_and_file_2002
*> rules: [GR-13.7.4-5, GR-13.18.63.4-3, GR-13.18.63.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB499 - the two sections whose VALUE clauses take effect ONLY at an INITIALIZE, carrying a
      *> FORMAT 2 (table) VALUE. ISO 13.18.63.4 GR11 imports general rules 1-8 and 10 into format 2, so these
      *> are the format-2 readings of GR3 and GR2; 14.9.20.4 GR5 c) 1. c) is the qualification and GR6 a) 3.
      *> the sender: "If the data item is a table element, the literal in the VALUE clause that corresponds to
      *> the occurrence being initialized determines the sending-operand."
      *>
      *> Every value below is COMPUTED FROM THE RULES. The table is `OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO
      *> (2)`: GR12-GR15 key "AA" to occurrence 1 and "BB" to occurrence 2 and leave occurrence 3 unspecified,
      *> so a correct INITIALIZE restores the first four characters and leaves the last two as they were - the
      *> leg that tells a per-occurrence map from a whole-table fill.
      *>
      *>   L  GR3 - "In the linkage section, VALUE clauses take effect only during the execution of an explicit
      *>      or implicit INITIALIZE statement." The caller passes an item it filled with dots, so the callee
      *>      reads [......] on entry - NOT the table values - and [AABB..] after INITIALIZE. The caller then
      *>      prints the same, because 14.9.20 operates on the argument itself (BY REFERENCE, 14.9.4.4).
      *>   R  GR2 - "In the file section, VALUE clauses take effect only during the execution of an INITIALIZE
      *>      statement. The initial value of the data items in the file section is undefined." The record is
      *>      given a known content first (MOVE ALL ".") precisely because the initial one is undefined and a
      *>      test may not assert it; INITIALIZE then gives [AABB..].
      *> COBOL-2002 because the format-2 (table) VALUE is post-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB499-LINK-FILE-2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb499-link-file.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 RE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "......".
       PROCEDURE DIVISION.
           CALL "PB499-LINK-FILE-SUB" USING A
           DISPLAY "CALLER=[" A "]"
           OPEN OUTPUT F
           MOVE ALL "." TO R
           DISPLAY "FILE-BEFORE=[" R "]"
           INITIALIZE R ALL TO VALUE
           DISPLAY "FILE-AFTER=[" R "]"
           CLOSE F
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB499-LINK-FILE-SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       PROCEDURE DIVISION USING L.
           DISPLAY "SUB-BEFORE=[" L "]"
           INITIALIZE L ALL TO VALUE
           DISPLAY "SUB-AFTER=[" L "]"
           GOBACK.
       END PROGRAM PB499-LINK-FILE-SUB.
       END PROGRAM PB499-LINK-FILE-2002.
*>--- test
*> id: pb499_table_value_by_section_2002
*> rules: [GR-13.7.4-5, GR-13.18.63.4-4, GR-13.18.63.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB499 - WHEN a FORMAT 2 (table) VALUE takes effect, by section. ISO 13.18.63.4 GR11 imports
      *> "General rules 1, 2, 3, 4, 5, 6, 7, 8, and 10 above" into format 2, so the format-2 carrier is governed
      *> by the same occasions as the format-1 one, and 14.9.20.4 GR5 c) 1. c) names the qualifying condition:
      *> "A table format VALUE clause is specified in the data description entry of the elementary item and that
      *> VALUE clause specifies a value for the particular occurrence of the elementary data item."
      *> The lane was once blind to that carrier entirely; PB418 routed the read through DataItem.ValueAt and
      *> this golden is the witness the rows were missing.
      *>
      *> Every value below is COMPUTED FROM THE RULES, not measured. The table is
      *> `OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2)` - 13.18.63.4 GR12-GR15 key "AA" to occurrence 1 and
      *> "BB" to occurrence 2, and occurrence 3 is NOT specified, which is the leg that tells a real
      *> per-occurrence map from a whole-table fill: GR5c1c qualifies only the occurrences the clause gives a
      *> value to, so occurrence 3 keeps whatever it held.
      *>
      *>   W  GR4 c) - an ordinary working-storage item takes its VALUE "when the object or runtime element is
      *>      placed in initial state, and during the execution of an INITIALIZE statement". So W starts
      *>      [AABB  ] (occurrence 3 is the category default, spaces), and after MOVE ALL "." + INITIALIZE it is
      *>      [AABB..] - the two keyed occurrences restored, the third left at the dots.
      *>   X  GR4 a) - "for external items, during the execution of an INITIALIZE statement", and NOT at initial
      *>      state. So X reads [      ] first and [AABB  ] only after the INITIALIZE.
      *>   B  GR4 b) - "for based items and their subordinate items, during the execution of an ALLOCATE or an
      *>      explicit or implicit INITIALIZE statement". ALLOCATE ... INITIALIZED gives [AABB  ].
      *>   P  GR4's closing paragraph - "When VALUE clauses take effect, data items with a VALUE clause are
      *>      initialized to the specified value and data items of class message-tag, class object, and class
      *>      pointer are initialized to null" - on the INITIALIZE occasion GR4 c) names, so a pointer holding a
      *>      live address is nulled by INITIALIZE ... ALL TO VALUE. 14.9.20.4 GR5 c) 1. a) is the qualification
      *>      (the CATEGORY, not a VALUE clause - 13.18.63.3 SR9 forbids one there) and GR6 a) 1. the sender.
      *> COBOL-2002 because the format-2 (table) VALUE, BASED and ALLOCATE are all post-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB499-BY-SECTION-2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W.
          05 WE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       01 X EXTERNAL.
          05 XE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       01 PTR USAGE POINTER.
       01 ANCHOR PIC X(3) VALUE "ABC".
       LINKAGE SECTION.
       01 B BASED.
          05 BE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       PROCEDURE DIVISION.
           DISPLAY "W-START=[" W "]"
           MOVE ALL "." TO W
           INITIALIZE W ALL TO VALUE
           DISPLAY "W-TOVAL=[" W "]"
           DISPLAY "X-START=[" X "]"
           INITIALIZE X ALL TO VALUE
           DISPLAY "X-TOVAL=[" X "]"
           ALLOCATE B INITIALIZED RETURNING PTR
           SET ADDRESS OF B TO PTR
           DISPLAY "B-ALLOC=[" B "]"
           SET PTR TO ADDRESS OF ANCHOR
           IF PTR = NULL DISPLAY "P-NULL" ELSE DISPLAY "P-SET" END-IF
           INITIALIZE PTR ALL TO VALUE
           IF PTR = NULL DISPLAY "P2-NULL" ELSE DISPLAY "P2-SET" END-IF
           GOBACK.
END PROGRAM PB499-BY-SECTION-2002.
*>--- test
*> id: pb1251-factory-linkage
*> rules: [SR-13.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1251 - ISO §2023:13.7.3 SR1 (cite.py --check 13.7.3 "The linkage section may be specified in a program definition" -> OK §2023:13.7.3 SR1):
      *> "The linkage section may be specified in a program definition, function definition, method definition, program prototype definition, or function prototype definition."
      *> A factory definition is none of those, so a LINKAGE SECTION written in the FACTORY
      *> paragraph's data division is a syntax-rule violation at EVERY edition with the OO facility.
      *> Before PB1251 it compiled clean and bound as persistent factory data. One table now judges it
      *> (OoDefinitionRules); the positive halves are the factory FILE / WORKING-STORAGE goldens
      *> (conformance:cases/_unassigned/oo_factory_file, oo_object_file).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1251FL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END FACTORY.
       END CLASS PB1251FL.
*>--- test
*> id: pb1251-object-linkage
*> rules: [SR-13.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1251 - ISO §2023:13.7.3 SR1 (cite.py --check 13.7.3 "The linkage section may be specified in a program definition" -> OK §2023:13.7.3 SR1):
      *> "The linkage section may be specified in a program definition, function definition, method definition, program prototype definition, or function prototype definition."
      *> A instance definition is none of those, so a LINKAGE SECTION written in the OBJECT
      *> paragraph's data division is a syntax-rule violation at EVERY edition with the OO facility.
      *> Before PB1251 it compiled clean and bound as persistent instance data. One table now judges it
      *> (OoDefinitionRules); the positive halves are the instance FILE / WORKING-STORAGE goldens
      *> (conformance:cases/_unassigned/oo_factory_file, oo_object_file).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1251OL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD M1.
       END OBJECT.
       END CLASS PB1251OL.
*>--- test
*> id: pb1115-prototype-group-subordinates
*> rules: [SR-13.7.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1115, row SR-13.7.3-2 -- ISO 13.7.3 SR2: "The
      *> description of the formal parameters and the returning item that
      *> appear in the linkage section of a function prototype or a
      *> program prototype shall match the description of the formal
      *> parameters and the returning item in the corresponding function
      *> definition or program definition" (10.6.2 SR2: "the signatures of
      *> these two compilation units shall be the same"). The prototype's
      *> group L-G is 05 PIC 9(2) then 05 PIC X(2); the definition's is
      *> PIC X(2) then PIC 9(2). Both groups are four character positions
      *> wide, so a width compare cannot tell them apart, but the
      *> subordinate entries -- which ARE a group's description (8.5.3.1:
      *> the elementary items' positions, lengths and clauses) -- differ:
      *> COBOL1513. Before the fix this compiled and the definition read
      *> the caller's "07XY" as D-A="07" (alphanumeric) and D-B="XY" as a
      *> PIC 9(2) field.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1GS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-G.
          05 L-A PIC 9(2).
          05 L-B PIC X(2).
       PROCEDURE DIVISION USING L-G.
       END PROGRAM P1GS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1GN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P1GS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-A PIC 9(2) VALUE 7.
          05 W-B PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL P1GS USING W-G
           STOP RUN.
       END PROGRAM PB1GN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1GSDEF AS "P1GS".
       DATA DIVISION.
       LINKAGE SECTION.
       01 D-G.
          05 D-A PIC X(2).
          05 D-B PIC 9(2).
       PROCEDURE DIVISION USING D-G.
       P-MAIN.
           DISPLAY "A=" D-A " B=" D-B
           GOBACK.
       END PROGRAM P1GSDEF.
*>--- test
*> id: pb1115_prototype_group_description
*> rules: [SR-13.7.3-2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1115, row SR-13.7.3-2 -- ISO 13.7.3 SR2: "The
      *> description of the formal parameters and the returning item that
      *> appear in the linkage section of a function prototype or a
      *> program prototype shall match the description of the formal
      *> parameters and the returning item in the corresponding function
      *> definition or program definition" (with 10.6.2 SR2: the
      *> signatures shall be the same; 8.13 stores "the description of
      *> the parameters" as the signature). A GROUP formal's description
      *> is its subordinate entries: 8.5.3.1 states when two group
      *> descriptions describe the same data -- each elementary item at the
      *> same relative position, of the same length, with the same ALIGNED,
      *> BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN,
      *> SYNCHRONIZED and USAGE clauses; intermediate GROUPING and the
      *> data-names are not among them.
      *> The prototype P1GQ declares 01 L-G (05 PIC 9(2), 05 PIC X(2)); the
      *> definition P1GQDEF AS "P1GQ" declares 01 D-G whose intermediate
      *> group D-S holds the PIC 9(2) and whose PIC X(2) follows it -- the
      *> same elementary layout under other names and another grouping, so
      *> the descriptions match and the program compiles (the negative
      *> pb1115-prototype-group-subordinates swaps the two fields).
      *> DERIVATION of the output. PB1G calls P1GQ (12.3.8.4 GR10 a): the
      *> in-group definition with the externalized name "P1GQ" is the
      *> program called) BY REFERENCE with W-G = "07" "XY". The definition
      *> displays its view of the group, A=07 B=XY, then adds 5 to D-A and
      *> moves "ZZ" to D-B; BY REFERENCE shares the storage, so the caller
      *> sees W-A=12 W-B=ZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1GQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-G.
          05 L-A PIC 9(2).
          05 L-B PIC X(2).
       PROCEDURE DIVISION USING L-G.
       END PROGRAM P1GQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P1GQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
          05 W-A PIC 9(2) VALUE 7.
          05 W-B PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL P1GQ USING W-G
           DISPLAY "W-A=" W-A " W-B=" W-B
           STOP RUN.
       END PROGRAM PB1G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1GQDEF AS "P1GQ".
       DATA DIVISION.
       LINKAGE SECTION.
       01 D-G.
          03 D-S.
             05 D-A PIC 9(2).
          03 D-B PIC X(2).
       PROCEDURE DIVISION USING D-G.
       P-MAIN.
           DISPLAY "A=" D-A " B=" D-B
           ADD 5 TO D-A
           MOVE "ZZ" TO D-B
           GOBACK.
       END PROGRAM P1GQDEF.
*>--- test
*> id: pb133-arg-conformance
*> rules: [SR-13.7.3-3, GR-14.8.2.3.2-L2.2, SR-14.9.4.3-25]
*> portable: unverified
*>---
      *> ISO 14.8.2.3.2 (elementary items passed BY REFERENCE, the NESTED-call regime): the definitions
      *> shall have the same PICTURE - a 9(6) argument against a 9(4) formal is EC-PROGRAM-ARG-MISMATCH
      *> at run time and a diagnostic at bind under AS NESTED, through THE one relation: the bind-time
      *> entry ParameterConformance asks the run-time ArgumentConformance.CallArgumentViolation
      *> (kb/Work PB133 wave C2, PB3101).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(6) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
