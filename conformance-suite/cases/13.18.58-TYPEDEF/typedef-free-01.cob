*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1304-typedef-renames-unresolved-operand
*> rules: [GR-13.18.58.4-1]
*> portable: unverified
*>---
*> kb/Work PB1304 - ISO 13.18.58.4 GR1: the RENAMES clauses of a TYPEDEF are part of the type, so the type's
*>   definition is only as good as its members: 13.18.45.3 SR4 requires data-name-2 and data-name-3 to be names of
*>   items "in the same record", and NOSUCH names nothing in a group defined with T, so the alias on R is
*>   refused at the group that is built from the type (COBOL1655, the diagnostic every RENAMES operand
*>   that names nothing draws).
*>   cite.py: OK  13.18.58.4 1)  (General rules)
*>   cite.py: OK  13.18.45.3 4)  (Syntax rules)
*> The positive twin is conformance/2002/pb1304_typedef_renames.cob.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1304N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T TYPEDEF.
    05  A PIC X.
    05  B PIC X.
    66  AB RENAMES A THRU NOSUCH.
01  R TYPE T.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
*>--- test
*> id: pb1304_typedef_renames
*> rules: [GR-13.18.58.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1304 - ISO 13.18.58.4 GR1: "Subordinate data description entries, condition-name entries, and
      *>   RENAMES clauses are part of the type declaration of that type. The data-names of the items described in
      *>   these subordinate entries may be referenced only as subordinate items of groups defined using the
      *>   type-name. If there is more than one such group, qualification with the name of the group is
      *>   necessary."
      *>   cite.py: OK  13.18.58.4 1)  (General rules)
      *> So the level-66 entries of T are part of T: every group defined with TYPE T has its OWN AB over its OWN
      *> A..B (13.18.45.4 GR2: an alphanumeric group item over the storage from A through B) and its own AA
      *> (GR1: all the attributes and the storage of A). R1 and R2 are records of the type, so a bare AB would be
      *> ambiguous and every reference below is qualified (the level-88 clones behave the same way); GRP holds
      *> two groups of the type inside one record, where the alias belongs to each group, not to the record.
      *>   cite.py: OK  13.18.45.4 2)  (General rules)
      *> The values are those the MOVEs store: R1 AB "XY" sets R1's A and B only; R2 is untouched until its own AB
      *> is written (the clones share nothing); G1 and G2 of GRP are written through their own aliases; AA of R1
      *> forwards to A (a numeric PIC 9 here would stay numeric - GR1 - so AA is a PIC X(1) and a MOVE through it
      *> is visible in A). U and V nest one type in another: V's P is a U, so P carries U's XY (a group INSIDE
      *> a record owns an alias, XY OF P OF W1) and V's own PQ spans P through Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1304A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X.
          05 B PIC X.
          66 AB RENAMES A THRU B.
          66 AA RENAMES A.
       01 R1 TYPE T.
       01 R2 TYPE T.
       01 GRP.
          05 G1 TYPE T.
          05 G2 TYPE T.
       01 U TYPEDEF.
          05 X PIC X.
          05 Y PIC X.
          66 XY RENAMES X THRU Y.
       01 V TYPEDEF.
          05 P TYPE U.
          05 Q PIC X.
          66 PQ RENAMES P THRU Q.
       01 W1 TYPE V.
       01 W2 TYPE V.
       PROCEDURE DIVISION.
       M1.
           MOVE "-" TO A OF R2
           MOVE "-" TO B OF R2
           MOVE "XY" TO AB OF R1
           DISPLAY A OF R1 B OF R1 A OF R2 B OF R2
           MOVE "PQ" TO AB OF R2
           MOVE "z" TO AA OF R1
           DISPLAY A OF R1 B OF R1 A OF R2 B OF R2
           DISPLAY "[" AB OF R1 "][" AB OF R2 "]"
           MOVE "12" TO AB OF G1
           MOVE "34" TO AB OF G2
           DISPLAY A OF G1 B OF G1 A OF G2 B OF G2 "[" AB OF G1 "]["
                   AB OF G2 "]"
           MOVE "ab" TO XY OF P OF W1
           MOVE "c" TO Q OF W1
           MOVE "dd" TO XY OF P OF W2
           DISPLAY "[" PQ OF W1 "][" PQ OF W2 "]"
           DISPLAY XY OF P OF W1 XY OF P OF W2
           GOBACK.
END PROGRAM PB1304A.
*>--- test
*> id: typedef_88
*> rules: [GR-13.18.58.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> level-88 condition-names inside a TYPEDEF (data-model D17 inc 3; ISO 13.18.58.4 GR1 - the 88s are PART of
      *> the type). Each TYPE reference clones its OWN copy of the condition-names, testing / SETting its own storage;
      *> the two records' 88s are independent, and the template's names are not globally referenceable (GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STATE-T TYPEDEF.
          05 ST-CODE PIC X.
             88 OPEN-ST   VALUE "O".
             88 CLOSED-ST VALUE "C".
       01 DOOR TYPE STATE-T.
       01 GATE TYPE STATE-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET OPEN-ST OF DOOR TO TRUE.
           MOVE "C" TO ST-CODE OF GATE.
           IF OPEN-ST OF DOOR
               DISPLAY "DOOR OPEN"
           END-IF.
           IF CLOSED-ST OF GATE
               DISPLAY "GATE CLOSED"
           END-IF.
           IF CLOSED-ST OF DOOR
               DISPLAY "DOOR CLOSED"
           ELSE
               DISPLAY "DOOR NOT CLOSED"
           END-IF.
           GOBACK.
END PROGRAM TYPEDEF-88.
*>--- test
*> id: pb1303-local-typedef-not-inherited
*> rules: [GR-13.18.58.4-3]
*> portable: unverified
*>---
      *> kb/Work PB1303 - a type-name NOT described with a GLOBAL clause is a LOCAL name (8.4.6.2.2: "When a ... type-name
      *>   is not a global name, it is a local name"), so a contained program that names it has no declaration to find.
      *>   13.18.58.4 GR3 applies the GLOBAL clause to the scope of the type-name; without it the scope is the declaring
      *>   source element alone. The positive twin is conformance/2002/pb1303_global_typedef_inherited.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1303N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X(2) VALUE "GL".
       PROCEDURE DIVISION.
           CALL "INNER1303"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY A OF R
           GOBACK.
       END PROGRAM INNER1303.
       END PROGRAM PB1303N1.
*>--- test
*> id: pb1303_global_typedef_inherited
*> rules: [GR-13.18.58.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1303 - A TYPE-NAME DESCRIBED WITH A GLOBAL CLAUSE IS A GLOBAL NAME, INHERITED BY EVERY CONTAINED PROGRAM.
      *>   13.18.58.4 GR3: "The GLOBAL clause applies to the scope of the type-name."
      *>   8.4.6.2.2: "A constant-name, file-name, record-name, report-name, screen-name, or type-name described with a
      *>     GLOBAL clause is a global name."  8.4.6.2.1 1) / 3): a global name of source element A is in the set of
      *>     names of every source element A contains, directly or indirectly, and a name declared in the referencing
      *>     element itself is the one referenced.
      *>   MID (directly contained) uses OUTER's T and declares its OWN GLOBAL U; LEAF (indirectly contained in OUTER,
      *>   directly in MID) uses T from OUTER (two levels out) and U from MID, NOT OUTER's U (the nearer declaration).
      *>   SHADOW1303 declares its OWN data item T (five characters): 8.4.6.2.1 3 a) - the name declared in the element
      *>   itself is the one referenced - so FUNCTION LENGTH (T) is 5, not the 3 positions of OUTER's type T.
      *>   Each leg can fail: an inherited type is refused as undefined (COBOL1530), or LEAF's U resolves to OUTER's
      *>   "OUT" instead of MID's "MID", or T's group description (the 88 and the numeric member) is lost in the copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1303OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF GLOBAL.
          05 A PIC X(2) VALUE "GL".
          05 B PIC 9 VALUE 7.
             88 B-SEVEN VALUE 7.
       01 U TYPEDEF GLOBAL.
          05 UA PIC X(3) VALUE "OUT".
       01 OWN-T TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "O=" A OF OWN-T B OF OWN-T
           CALL "MID"
           CALL "SHADOW1303"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U TYPEDEF GLOBAL.
          05 UA PIC X(3) VALUE "MID".
       01 M TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "M=" A OF M B OF M
           IF B-SEVEN OF M
              DISPLAY "M88"
           END-IF
           CALL "LEAF"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L TYPE U.
       01 L2 TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "L=" UA OF L " " A OF L2
           GOBACK.
       END PROGRAM LEAF.
       END PROGRAM MID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHADOW1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY "S=" FUNCTION LENGTH (T)
           GOBACK.
       END PROGRAM SHADOW1303.
       END PROGRAM PB1303OK.
*>--- test
*> id: pb3682_global_typedef_picture_less_group_usage
*> rules: [GR-13.18.58.4-3, GR-13.18.60.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3682 - 13.18.58.4 GR3: "The GLOBAL clause applies to the scope of the type-name" - a contained program copies the
      *> container's declaration, which the container's own bind has completed already. The group's picture-less BINARY-LONG
      *> members keep their usage through that second copy: both programs' subjects hold two members, each its own value.
      *> Each leg can fail: the copy is refused for a PICTURE it must not carry, or loses a member.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF GLOBAL USAGE BINARY-LONG.
          05 A.
          05 B.
       01 W TYPE TG.
       01 N PIC 9(2).
       PROCEDURE DIVISION.
           MOVE 3 TO A OF W
           MOVE 4 TO B OF W
           CALL "P3682LI"
           ADD A OF W TO B OF W GIVING N
           DISPLAY N
           GOBACK.
           IDENTIFICATION DIVISION.
           PROGRAM-ID. P3682LI.
           DATA DIVISION.
           WORKING-STORAGE SECTION.
           01 X TYPE TG.
           01 M PIC 9(2).
           PROCEDURE DIVISION.
               MOVE 5 TO A OF X
               MOVE 6 TO B OF X
               ADD A OF X TO B OF X GIVING M
               DISPLAY M
               GOBACK.
           END PROGRAM P3682LI.
           END PROGRAM P3682L.
*>--- test
*> id: pb1301-strong-elementary-through-type
*> rules: [SR-13.18.58.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.58.3 SR1: 'If the subject of the entry is an elementary
      *>   item, the STRONG phrase shall not be specified.' T TYPEDEF STRONG
      *>   TYPE E is elementary by 13.18.57.4 GR1 (E is PIC X(3)), exactly as
      *>   T TYPEDEF STRONG PIC X(3) is (kb/Work PB1301).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1301NEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E TYPEDEF PIC X(3).
       01 T TYPEDEF STRONG TYPE E.
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
*>--- test
*> id: pb1302-recursive-typedef-unreferenced
*> rules: [SR-13.18.58.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.58.3 SR2: 'The description of the subject of the entry,
      *>   including its subordinate items, shall not contain a TYPE clause
      *>   that directly or indirectly references this type definition.'
      *>   T1 -> T2 -> T1, and NO storage item references either: the rule is
      *>   a property of the declaration (kb/Work PB1302).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1302NRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 A TYPE T2.
       01 T2 TYPEDEF.
          05 B TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHABLE"
           STOP RUN.
*>--- test
*> id: pb1302_forward_type_and_same_as
*> rules: [SR-13.18.58.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1302 - each type declaration is completed as a declaration,
      *>   so a TYPE clause naming a LATER declaration, and a SAME AS naming a
      *>   later entry, expand whatever order the entries are written in.
      *> ISO 13.18.58.3 SR2 forbids only a TYPE clause that directly or
      *>   indirectly references the declaration it is in; none does here.
      *> Expected: PQS/UVW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1302FWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 A TYPE T2.
          05 A2 PIC X.
       01 T2 TYPEDEF.
          05 B PIC X(2).
       01 R TYPE T1.
       01 G.
          05 GX PIC X.
          05 GY SAME AS H.
       01 H PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQ" TO B OF A OF R
           MOVE "S" TO A2 OF R
           MOVE "UVW" TO GY
           DISPLAY R "/" GY
           GOBACK.
END PROGRAM PB1302FWD.
