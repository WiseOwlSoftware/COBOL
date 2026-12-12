*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-usage
*> rules: [GR-13.18.60.4-9, GR-13.18.63.4-4, DOC-A.1-212, FMT-13.18.60.2, GR-8.4.3.10.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 - USAGE MESSAGE-TAG (ISO 13.18.60.4 GR9; the message-tag class of 8.5.2.1 Table 2).
      *> GR9: "The MESSAGE-TAG clause specifies that a data item is a message-tag data item and contains an
      *> implementor-defined value that identifies a message and a server or requestor. The class and category
      *> of a message-tag data item are message-tag." (cite.py --check 13.18.60.4 OK, General rules 9.)
      *> 13.18.63.4 GR4: "data items of class message-tag, class object, and class pointer are initialized to
      *> null" (cite.py --check 13.18.63.4 OK, General rules 4), so a message tag that no statement has touched
      *> is NULL: the relation condition `T1 = NULL` (8.8.4.2.1 item 9; 8.4.3.10.3 SR1 b) is true.
      *> A message tag is declarable at level 1 and inside a strongly-typed group (13.18.60.3 SR14); both are here.
      *> A strongly-typed group's items are initialized the same way, so the tag inside G1 is NULL too.
      *> DOC-A.1-212 (Annex A.1 item 212, docs/CONFORMANCE.md section 7): the size of a message-tag data item
      *> is implementor-defined and is eight bytes here, the slot every class-pointer and class-object item
      *> takes (DOC-A.1-210), so FUNCTION BYTE-LENGTH of the strongly-typed group X(3) + tag + 9(2) is 3 + 8 + 2 = 13
      *> and of the tag alone is 8.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGUSAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3).
          05 TGT USAGE MESSAGE-TAG.
          05 TGB PIC 9(2).
       01 G1 TYPE TG.
       01 T1 USAGE MESSAGE-TAG.
       01 BLEN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           IF T1 = NULL
              DISPLAY "T1 IS NULL"
           ELSE
              DISPLAY "T1 NOT NULL"
           END-IF
           IF TGT OF G1 = NULL
              DISPLAY "TGT IS NULL"
           ELSE
              DISPLAY "TGT NOT NULL"
           END-IF
           MOVE FUNCTION BYTE-LENGTH(T1) TO BLEN
           DISPLAY "TAG BYTES " BLEN
           MOVE FUNCTION BYTE-LENGTH(G1) TO BLEN
           DISPLAY "GROUP BYTES " BLEN
           GOBACK.
       END PROGRAM MSGTAGUSAGE.
*>--- test
*> id: pb488-usage-clause-on-level-66
*> rules: [SR-13.18.60.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.3 syntax rule 1 - "The USAGE clause shall not be specified in a data description
*> entry that has a level-number of 66 or 88."
*>
*> The LEVEL-66 half. The grammar makes `renamesClause` a whole alternative of `dataDescriptionBody`, so a
*> 66 entry cannot carry a clause list at all and the USAGE clause has nowhere to attach. The rejection is
*> therefore a parse-level one; this golden pins that the shape is refused at every edition, which is what
*> SR1 requires of the compiler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-USAGE-ON-66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 R1 RENAMES A THRU B USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY R1
           STOP RUN.
*>--- test
*> id: pb488-usage-clause-on-level-88
*> rules: [SR-13.18.60.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.3 syntax rule 1 - "The USAGE clause shall not be specified in a data description
*> entry that has a level-number of 66 or 88."
*>
*> The LEVEL-88 half. It is refused by the level-number domain screen: 13.16.2 formats 3 and 4 are the only
*> shapes level-number 88 may take and both are written `88 [condition-name] value-clause .`, so an entry
*> whose body is not a value clause alone is a format-1 entry and 13.18.33.4 GR2c then restricts its
*> level-number to 77 or 1 through 49. kb/Work PB488 adjudicated SR1 as PARTIAL against a tree where this
*> program compiled AND RAN with the clause inert; the level-number domain landed with PB485 and closed it.
*> This golden is the witness that makes the rule's enforcement observable rather than incidental.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-USAGE-ON-88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       88 C VALUE "ABC" USAGE DISPLAY.
       PROCEDURE DIVISION.
           IF C DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: pb2018-index-data-item-in-relation-expression
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB2018 - the index DATA ITEM half. 13.18.60.3 SR10 lets an index data item be referenced in "a
      *> relation condition", the relation's operand; inside an arithmetic expression it is an operand of the
      *> expression, and 8.8.1.1 admits only numeric data items, and an index data item is class index (8.5.2.1
      *> Table 2), never numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2018IDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 3.
       PROCEDURE DIVISION.
           IF N < IDX + 1 DISPLAY "UNDER-REJECT" END-IF
           STOP RUN.
*>--- test
*> id: pb215-rw-varying-index-data-item
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB215. ISO 13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation condition, an
      *> intrinsic function argument" ... - the report writer's VARYING (13.18.64)
      *> is not on the list, so FROM IDX is an arithmetic operand of class index,
      *> which 8.8.1.1 does not admit. It was bound under the SET/relation window.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb215n4.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       WORKING-STORAGE SECTION.
       01  IDX USAGE INDEX.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K FROM IDX BY 1 SOURCE K.
       PROCEDURE DIVISION.
       MAIN.
           SET IDX TO 2
           OPEN OUTPUT PRT.
           INITIATE R-RE.
           GENERATE DET-A.
           TERMINATE R-RE.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb215-subscript-compound-index-data-item
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB215. ISO 13.18.60.3 SR10's closed list ("a SEARCH or SET
      *> statement, a relation condition, an intrinsic function argument" ...)
      *> has no subscript entry; 13.18.38.3 r7 admits only an index-NAME "as a
      *> subscript". A SIMPLE subscript E(IDX) was already refused; a COMPOUND
      *> segment the renderer hands to the materializer (a depth-0 slash) was
      *> bound under the context that admitted an index DATA item, and computed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB215N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       01 R  PIC X.
       01 T.
          05 E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO T
           SET IDX TO 2
           MOVE E(IDX / 1) TO R
           DISPLAY "R=" R
           STOP RUN.
*>--- test
*> id: pb543-odo-depending-index-data-item
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB543 - 13.18.38.3 SR17: data-name-1 of OCCURS ... DEPENDING ON "shall describe an integer". The code
      *> comment already said "an index item is NOT an integer data item" (8.5.2.1 Table 2: class index), but the
      *> test was the pattern Category: Numeric, Scale: 0, which USAGE INDEX satisfies, and 13.18.60.3 SR10 lists no
      *> OCCURS clause among the contexts that may reference an index data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB543ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IZ USAGE INDEX.
       01 T.
          02 E PIC X OCCURS 1 TO 5 DEPENDING ON IZ.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb543-string-pointer-index-data-item
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB543 - 14.9.43.3 SR7: "Identifier-4 shall be described as an elementary numeric integer data item".
      *> An index data item is class index (8.5.2.1 Table 2), and 13.18.60.3 SR10 lists no STRING statement among the
      *> contexts that may reference one. Its storage profile is category numeric at scale zero, so the pointer screen
      *> accepted it and the statement stored a character count into an index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB543STR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 S PIC X(10) VALUE "ABC".
       01 R PIC X(10).
       PROCEDURE DIVISION.
           STRING S DELIMITED BY SIZE INTO R WITH POINTER IX
           STOP RUN.
*>--- test
*> id: pb543-unstring-tallying-index-data-item
*> rules: [SR-13.18.60.3-10]
*> portable: unverified
*>---
      *> kb/Work PB543 - 14.9.48.3 SR5: identifier-8 (TALLYING IN) "shall reference integer data items"; an index
      *> data item is class index (8.5.2.1 Table 2) and 13.18.60.3 SR10 lists no UNSTRING statement among the contexts
      *> that may reference one. The COUNT IN and POINTER operands take the same screen (14.9.48.3 SR5, SR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB543UNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 S PIC X(10) VALUE "A B C".
       01 R PIC X(10).
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED BY ALL SPACE INTO R TALLYING IN IX
           STOP RUN.
*>--- test
*> id: pb416-initialize-target-class-index
*> rules: [SR-13.18.60.3-10, SR-14.9.20.3-1]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR1: "Identifier-1 shall be strongly typed or of class alphabetic,
*> alphanumeric, boolean, message-tag, national, numeric, object, or pointer." 8.5.2.1 Table 2 lists NINE
*> classes and the rule admits eight, so the whole rule is one exclusion: class INDEX, which 8.5.2.8 gives to
*> "an elementary data item explicitly or implicitly described as usage index". The rule and its class list
*> are COBOL-85, so the rejection holds at every edition.
*> Before PB416 this compiled clean, stored nothing and printed nothing: 14.9.20.4 GR5a1's exclusion of an
*> index item CONTAINED IN identifier-1 was being applied to identifier-1 ITSELF, turning a syntax error into
*> a silent no-op. That exclusion's own silence is still correct and is pinned by the POSITIVE control,
*> conformance-suite/cases/14.9.20-INITIALIZE/pb416_initialize_operand_screens_85, whose G contains a subordinate USAGE INDEX item
*> that INITIALIZE G skips without a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE IDX.
           STOP RUN.
*>--- test
*> id: pb416-initialize-replacing-index-sender
*> rules: [SR-13.18.60.3-10, SR-14.9.20.3-4]
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR4 reaching 14.9.25.3 SR1, the MOVE rule about the OPERAND rather than the
*> pair: "The class of identifier-1 or identifier-2 shall not be index, message-tag, object, or pointer."
*> An index data item (8.5.2.8) may be referenced only where 13.18.60.3 SR10's closed list admits it, and a
*> MOVE sending item is not on that list — so `MOVE IX TO <an item of category NUMERIC>` is not a valid MOVE
*> statement and the REPLACING pair SR4 describes does not exist.
*> This refusal is not a pair test and short-circuits the whole REPLACING item: an index sending operand makes
*> the implicit MOVE invalid for every category the item names.
*> Measured before PB416: this compiled clean and stored 0000 — the index item's storage representation read
*> as a number, which is exactly what 8.5.2.1 Table 2's separate INDEX class exists to prevent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       01 G.
          05 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING NUMERIC DATA BY IX.
           STOP RUN.
*>--- test
*> id: pb495_group_usage_applies_to_each_leaf
*> rules: [SR-13.18.60.3-13, GR-13.18.60.4-1, GR-13.18.60.4-12, GR-13.18.60.4-13, GR-13.18.60.4-21]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB495 — ISO §2023:13.18.60.4 GR1: "If the USAGE clause is specified or implied at a group level,
      *> it applies only to each elementary item in the group. Unless the GROUP-USAGE clause is also specified
      *> or implied, the USAGE clause applies only to each elementary item in the group and not to the group
      *> itself." So a PICTURE-LESS elementary item under a group that wrote a picture-less usage IS an item of
      *> that usage — §2023:13.16.3 SR8 makes the PICTURE not merely optional but PROHIBITED there ("the PICTURE
      *> clause shall not be specified ... for an item whose usage is binary-char, binary-short, binary-long,
      *> binary-double, float-short, float-long, float-extended, index, ...") — and the group is the sum of
      *> those items, never a scalar of the usage's own type.
      *>
      *> EXPECTED VALUES, DERIVED — every width is fixed by the usage, not by any picture:
      *>   BINARY-CHAR/-SHORT/-LONG/-DOUBLE = 1/2/4/8 bytes. §2023:13.18.60.4 GR12 fixes the minimum ranges
      *>     (-2**7..2**7, -2**15..2**15, -2**31..2**31, -2**63..2**63 signed) and GR21 leaves the length to
      *>     the implementor; WiseOwl COBOL's determination is the two's-complement width that exactly spans each
      *>     range (docs/CONFORMANCE.md — 1, 2, 4 and 8 bytes).
      *>   FLOAT-SHORT / FLOAT-LONG = 4/8 bytes. §2023:13.18.60.4 GR13 leaves "the size and permitted range" to the
      *>     implementor with float-short <= float-long; WiseOwl COBOL maps them to IEEE binary32 / binary64.
      *>   INDEX = 8 bytes. §2023:13.18.60.4 GR10 leaves an index data item's representation to the implementor;
      *>     WiseOwl COBOL's is the 8-byte occurrence number.
      *>   The GROUP's byte length is the sum of its leaves: G-TWO holds two BINARY-SHORT items = 4.
      *>   The DISPLAY images on the V= line are the same derivation read as DIGIT POSITIONS: GR12's
      *>     minimum ranges span 3 / 5 / 10 / 19 decimal digits for binary-char/-short/-long/-double, so a
      *>     BINARY-SHORT item renders 5 digits (12 -> "00012") and a BINARY-LONG item 10 with the sign a
      *>     non-DISPLAY usage has no zoned overpunch for (-1 -> "-0000000001"; docs/CONFORMANCE.md
      *>     DOC-A.1-56). The inherited A-SHORT and the written-clause C-SHORT print IDENTICALLY: that is
      *>     GR1's whole content.
      *> Before PB495 each of these leaves was a ZERO-LENGTH cell with no diagnostic, the FLOAT groups emitted
      *> the GROUP as a scalar float (a raw Roslyn CS1061 on every member reference), and `MOVE 12 TO A-SHORT`
      *> crashed the compiler with a NullReferenceException in MoveEmitter.
      *>
      *> COBOL-2002: BINARY-CHAR/-SHORT/-LONG/-DOUBLE and FLOAT-SHORT/-LONG are 2002 additions (COBOL0900
      *> below it); USAGE INDEX is COBOL-85. The 2023 twin adds nothing this leg does not already pin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB495GR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-CHAR   USAGE BINARY-CHAR.
           05 A-CHAR.
       01 G-SHORT  USAGE BINARY-SHORT.
           05 A-SHORT.
       01 G-LONG   USAGE BINARY-LONG.
           05 A-LONG.
       01 G-DOUBLE USAGE BINARY-DOUBLE.
           05 A-DOUBLE.
       01 G-FSHORT USAGE FLOAT-SHORT.
           05 A-FSHORT.
       01 G-FLONG  USAGE FLOAT-LONG.
           05 A-FLONG.
       01 G-INDEX  USAGE INDEX.
           05 A-INDEX.
       01 G-TWO    USAGE BINARY-SHORT.
           05 A-ONE.
           05 A-TWO.
      *> The control: the same items with the clause written on the ELEMENTARY entry instead of the group.
      *> GR1 makes the two spellings the same item, so every width below matches its inherited twin.
       01 C-GROUP.
           05 C-SHORT USAGE BINARY-SHORT.
       01 T-IX.
           05 T-E OCCURS 5 INDEXED BY T-X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12 TO A-SHORT
           MOVE -1 TO A-LONG
           MOVE 12 TO C-SHORT
      *> The index data item is set FROM AN INDEX-NAME: ISO 14.9.39.3 SR3 forbids
      *> arithmetic-expression-1 when identifier-1 is of class index (kb/Work PB212).
           SET T-X TO 3
           SET A-INDEX TO T-X
           DISPLAY "W=" FUNCTION BYTE-LENGTH(A-CHAR)
               " " FUNCTION BYTE-LENGTH(A-SHORT)
               " " FUNCTION BYTE-LENGTH(A-LONG)
               " " FUNCTION BYTE-LENGTH(A-DOUBLE)
               " " FUNCTION BYTE-LENGTH(A-FSHORT)
               " " FUNCTION BYTE-LENGTH(A-FLONG)
               " " FUNCTION BYTE-LENGTH(A-INDEX)
           DISPLAY "GRP=" FUNCTION BYTE-LENGTH(G-TWO)
               " CTL=" FUNCTION BYTE-LENGTH(C-SHORT)
               " " FUNCTION BYTE-LENGTH(C-GROUP)
           DISPLAY "V=" A-SHORT " " A-LONG " " C-SHORT
      *> Compared with the INDEX-NAME it was set from: ISO 8.8.4.2.13 row 3 pairs an index data item only
      *> with "an index-name or another index data item" - `A-INDEX = 3` is outside that list (kb/Work PB1468).
           IF A-INDEX = T-X
               DISPLAY "IDX=OK"
           ELSE
               DISPLAY "IDX=BAD"
           END-IF
           GOBACK.
END PROGRAM PB495GR1.
