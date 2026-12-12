      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1054_renames_thru_binary_packed_span
      *> rules: [GR-13.18.45.4-2, 1985-GR-VI.5.11.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads an
      *> item whose representation the implementor specifies: "Each
      *> implementor specifies the precise effect of the USAGE IS
      *> COMPUTATIONAL clause upon the alignment and representation"
      *> (§1985:VI.5.14.4 GR4; BINARY GR3 and PACKED-DECIMAL GR9 say
      *> the same), and the bytes it shows are read through another
      *> description of the same storage, or copied with no conversion.
      *> the expected output reads a signed item whose SIGN clause is
      *> absent or not SEPARATE: "the implementor will define the
      *> position and representation of the operational sign"
      *> (§1985:VI.5.12.4 GR4), so what a DISPLAY, a REDEFINES view or
      *> a byte copy shows of it is the implementor's. No portable
      *> program observes the expected lines, so the test stays out of
      *> the portable suite and WiseOwl alone runs it.
      *> kb/Work PB1054 - a RENAMES ... THROUGH alias over a span holding BINARY and
      *> PACKED-DECIMAL members. ISO 13.18.45.4 GR2: "data-name-1 defines an
      *> alphanumeric group item that includes all elementary items starting with
      *> data-name-2 ... and concluding with data-name-3", so RN is the 7-byte
      *> storage area RA RB RP RC: two characters, the 2 bytes of the binary item,
      *> the 2 bytes of the packed item, one character. Sending RN moves those
      *> bytes; receiving into RN stores bytes that each renamed item then reads
      *> as its own usage (13.18.45.3 SR8 bars only class object, message-tag
      *> and pointer members, variable-length items and occurs-depending tables).
      *> R2 has the same layout, so a byte-for-byte round trip through SAVE shows
      *> the alias carries the binary and packed bytes in both directions.
      *> MEASURED BEFORE THE FIX: the span was DEFERRED - a COBOL1756 warning
      *> and NotImplementedCobolFeatureException at run time - for every member
      *> that was not usage display or national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1054SPAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 RA PIC X(2) VALUE "AB".
          05 RB PIC 9(4) BINARY VALUE 12.
          05 RP PIC S9(3) PACKED-DECIMAL VALUE -5.
          05 RC PIC X VALUE "C".
       66 RN RENAMES RA THRU RC.
       66 RM RENAMES RA THRU RB.
       01 R2.
          05 R2A PIC X(2).
          05 R2B PIC 9(4) BINARY.
          05 R2P PIC S9(3) PACKED-DECIMAL.
          05 R2C PIC X.
       01 SAVE PIC X(7).
       01 OK1 PIC X.
       01  R2B-E PIC ZZZ9.
       01  R2P-E PIC +999.
       01  RB-E PIC ZZZ9.
       01  RP-E PIC +999.
       PROCEDURE DIVISION.
       MAIN.
      *> 1 - sending: the alias's bytes land in R2 and read back by usage.
           MOVE RN TO SAVE.
           MOVE SAVE TO R2.
           MOVE R2B TO R2B-E
           MOVE R2P TO R2P-E
           DISPLAY "SENT=" R2A " " R2B-E " " R2P-E " " R2C.
           IF RN = SAVE DISPLAY "EQUAL" ELSE DISPLAY "DIFFERENT".
      *> 2 - receiving: bytes stored through the alias read back by usage.
           MOVE "XY" TO R2A.
           MOVE 345 TO R2B.
           MOVE -77 TO R2P.
           MOVE "Z" TO R2C.
           MOVE R2 TO SAVE.
           MOVE SAVE TO RN.
           MOVE RB TO RB-E
           MOVE RP TO RP-E
           DISPLAY "RECEIVED=" RA " " RB-E " " RP-E " " RC.
      *> 3 - the alias as one receiver of several (kb/Work PB70's receiver
      *> list - it used to be the negative that pinned this span as deferred):
      *> "X" fills the 4-byte group RM with "X" and three spaces, so RB's two
      *> binary bytes are X"2020", the value 8224.
           MOVE "X" TO OK1 RM.
           MOVE RB TO RB-E
           DISPLAY "LIST=" OK1 " " RA " " RB-E.
           EXIT PROGRAM.
       END PROGRAM PB1054SPAN.
      *>--- test
      *> id: pb3563_renames_thru_numeric_leaf_characters
      *> rules: [GR-13.18.45.4-2, GR-14.9.25.4-4, 1985-GR-VI.5.11.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable. A numeric item's DISPLAY form is the
      *> implementor's (§1985:VI.6.10.4 GR1), so leg 5 shows R-B through
      *> the numeric-edited item ED PIC ZZ9, whose form its PICTURE fixes
      *> ("The suppression of leading zeros in numeric character
      *> positions is indicated by the use of the alphabetic character",
      *> §1985:VI.5.9.5 GR8): 123 shows as 123. Leg 11 shows the three
      *> characters the group move left in RE-B through RE-X, an
      *> alphanumeric view of the same storage; the move copies them
      *> "treated exactly as if it were an alphanumeric to alphanumeric
      *> elementary move" (§1985:VI.6.19.4 GR5), so RE-X holds ABC.
      *> kb/Work PB3563 - a store through a RENAMES ... THROUGH alias deposits the
      *> sending CHARACTERS into the numeric DISPLAY leaf it spans; it never
      *> converts them. ISO 13.18.45.4 GR2: "When the THROUGH phrase is specified,
      *> data-name-1 defines an alphanumeric group item that includes all
      *> elementary items starting with data-name-2 ...", so a move to the alias
      *> is a group move, and 14.9.25.4 GR4: "Any move that is not an elementary
      *> move ... is treated exactly as if it were an alphanumeric to alphanumeric
      *> elementary move, except that there is no conversion of data from one
      *> form of internal representation to another". R-AC is the seven
      *> characters R-A R-B R-C, so MOVE "XXXXXXX" TO R-AC leaves "XXX" in R-B and
      *> DISPLAY R-AC shows XXXXXXX, where the defect stored XX000XX.
      *> Why each leg can fail: leg 1 and 2 (the alias, then the class test of
      *> the spanned leaf, which holds no digits); leg 3 (the plain group
      *> control, which already conformed); leg 4 (an alias whose numeric leaf
      *> the program never names, which converted too); legs 5-6 (valid digits
      *> still flow both ways through the same leaf); legs 7-9 (a figurative
      *> constant and an INSPECT REPLACING through the alias are characters
      *> too); legs 10-11 (the numeric leaf is a REDEFINES class member, which
      *> the same two rules do not exempt: through the alias, and as the
      *> receiver of a group move).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3563MOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 R-A PIC X(2) VALUE "AB".
          05 R-B PIC 9(3) VALUE 123.
          05 R-C PIC X(2) VALUE "CD".
       66 R-AC RENAMES R-A THROUGH R-C.
       01 G.
          05 G-A PIC X(2).
          05 G-B PIC 9(3).
          05 G-C PIC X(2).
       01 Q.
          05 Q-A PIC X(2) VALUE "AB".
          05 Q-B PIC 9(3) VALUE 123.
          05 Q-C PIC X(2) VALUE "CD".
       66 Q-AC RENAMES Q-A THROUGH Q-C.
       01 RV.
          05 RV-A PIC X(2) VALUE "AB".
          05 RV-B PIC 9(3) VALUE 123.
          05 RV-B2 REDEFINES RV-B PIC 9V99.
          05 RV-C PIC X(2) VALUE "CD".
       66 RV-AC RENAMES RV-A THROUGH RV-C.
       01 SG.
          05 SG-1 PIC X(3) VALUE "ABC".
       01 RE.
          05 RE-B PIC 9(3).
          05 RE-B2 REDEFINES RE-B PIC 9V99.
          05 RE-X REDEFINES RE-B PIC X(3).
       01 ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "XXXXXXX" TO R-AC
           DISPLAY "1 [" R-AC "]"
           IF R-B IS NUMERIC DISPLAY "2 NUMERIC"
              ELSE DISPLAY "2 NOT NUMERIC"
           END-IF
           MOVE "XXXXXXX" TO G
           DISPLAY "3 [" G "]"
           MOVE "XXXXXXX" TO Q-AC
           DISPLAY "4 [" Q-AC "]"
           MOVE "AB123CD" TO R-AC
           MOVE R-B TO ED
           DISPLAY "5 " ED
           ADD 1 TO R-B
           DISPLAY "6 [" R-AC "]"
           MOVE SPACES TO R-AC
           DISPLAY "7 [" R-AC "]"
           IF R-B IS NUMERIC DISPLAY "8 NUMERIC"
              ELSE DISPLAY "8 NOT NUMERIC"
           END-IF
           INSPECT R-AC REPLACING ALL SPACE BY "Z"
           DISPLAY "9 [" R-AC "]"
           MOVE "XXXXXXX" TO RV-AC
           DISPLAY "10 [" RV-AC "]"
           MOVE SG TO RE-B
           DISPLAY "11 [" RE-X "]"
           EXIT PROGRAM.
       END PROGRAM PB3563MOVE.
      *>--- test
      *> id: pb1283_renames_legal
      *> rules: [SR-13.18.45.3-2, SR-13.18.45.3-5, SR-13.18.45.3-11, 1985-SR-VI.5.11.3-2, 1985-SR-VI.5.11.3-8]
      *> accept: [85]
      *>---
      *> kb/Work PB1283 - THE LEGAL RENAMES SHAPES NEXT TO THE ENTRY RULES (negatives pb1283-renames-*).
      *>   13.18.45.3 SR11: data-name-3 neither begins before nor ends at or before data-name-2, so G THRU C and A THRU C
      *>   are legal and the alias is the window from data-name-2's first character to data-name-3's last (13.18.45.4
      *>   GR1/GR2): X1 = "ABCDEF", X2 = G..C = "ABCDEF", X3 (no THRU) = B = "CD". SR2: the RENAMES entries immediately follow
      *>   the last entry of THEIR record (X4 follows S, not R). SR5: operands are items inside the record, never the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G.
             10 A PIC X(2) VALUE "AB".
             10 B PIC X(2) VALUE "CD".
          05 C PIC X(2) VALUE "EF".
          05 D PIC X(2) VALUE "GH".
       66 X1 RENAMES A THRU C.
       66 X2 RENAMES G THRU C.
       66 X3 RENAMES B.
       01 S.
          05 T PIC X(2) VALUE "ST".
       66 X4 RENAMES T.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY X1 "|" X2 "|" X3 "|" X4
           EXIT PROGRAM.
       END PROGRAM PB1283OK.
      *>--- test
      *> id: pb93-renames-undefined-operand
      *> rules: [SR-13.18.45.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.45.3 SR4: RENAMES data-name-2 and data-name-3 "shall be names of elementary items or groups of
      *> elementary items in the same record" - an operand naming nothing was skipped silently (kb/Work PB93).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB93N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X(2) VALUE "ab".
          05 B PIC X(2) VALUE "cd".
       66 AB RENAMES A THRU NOPE.
       PROCEDURE DIVISION.
           DISPLAY AB.
           STOP RUN.
      *>--- test
      *> id: l1c24-renames-subscripted-operand
      *> rules: [SR-13.18.45.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.45.3 SR7 — RENAMES data-name-2 written subscripted
      *> "Data-name-2 and data-name-3 shall not be subscripted."
      *>   cite.py --check 13.18.45.3 "Data-name-2 and data-name-3
      *>   shall not be subscripted."
      *>     -> OK §2023:13.18.45.3 SR7 (Syntax rules)
      *> R-A(1) is a well-formed subscripted reference to a table
      *> element of record R. SR7 forbids the subscript as such; the
      *> RENAMES operand position admits only a (qualified) data-name.
      *> Every well-formed subscripted reference names an item subject
      *> to an OCCURS clause, so SR3's OCCURS prohibition necessarily
      *> co-applies — SR7 cannot be isolated from SR3 by any source.
      *> The .err pins the subscript diagnostic (the operand is not a
      *> data-name because it carries a subscript), not an OCCURS one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 R-A PIC X(2) OCCURS 3 TIMES.
          05 R-B PIC X(2).
       66 X1 RENAMES R-A(1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY R-B.
           STOP RUN.
      *>--- test
      *> id: pb1284_renames_range_fixed
      *> rules: [SR-13.18.45.3-8, 1985-SR-VI.5.11.3-6]
      *> accept: [85]
      *>---
      *> kb/Work PB1284 — ISO/IEC 1989:2023 §2023:13.18.45.3 SR8 bars an occurs-depending table WITHIN a RENAMES range
      *> ("None of the items within the range, including data-name-2 and data-name-3, if specified, shall be ...
      *> a variable-length data item, or an occurs-depending table"); the range is §2023:13.18.45.4 GR2's, "all
      *> elementary items starting with data-name-2 ... and concluding with data-name-3". The record below ENDS in
      *> an occurs-depending table, and every range here stops before it, so each
      *> alias is legal and is the storage window it names:
      *>   X1 = A THRU B            = "AB" + "CDE"          -> ABCDE
      *>   X2 = G (no THRU, GR1)    = G's own description    -> CDE (B is G's only subordinate)
      *>   X3 = A THRU G            = the same window as X1  -> ABCDE
      *> (No edition change to SR8 is recorded in docs/VERSION_CHANGE_REFERENCE.md, so this holds at every
      *> edition.) Hand-derived stdout:
      *>   [ABCDE][CDE][ABCDE]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 G.
             10 B PIC X(3) VALUE "CDE".
          05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       66 X1 RENAMES A THRU B.
       66 X2 RENAMES G.
       66 X3 RENAMES A THRU G.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "[" X1 "][" X2 "][" X3 "]".
           EXIT PROGRAM.
       END PROGRAM PB1284RF.
