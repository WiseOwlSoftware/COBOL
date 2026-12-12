*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1283-renames-thru-occurs-operand
*> rules: [SR-13.18.45.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR3 - data-name-3 carries an OCCURS clause.
      *>   cite.py --check 13.18.45.3 "Data-name-1, data-name-2 and data-name-3 shall not be subject to any OCCURS clauses" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 B PIC X VALUE "C".
          05 C PIC X OCCURS 3 VALUE "D".
       66 X1 RENAMES B THRU C.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb986_renames_through_table_window
*> rules: [SR-13.18.45.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB986 - ISO 13.18.45.3 SR3: "Data-name-1, data-name-2 and data-name-3 shall not be subject to
      *>   any OCCURS clauses." The rule bars an OCCURS on the three NAMED operands only; a table that lies
      *>   INSIDE the range they delimit is legal (SR8 bars only a variable-length item or an occurs-depending
      *>   table from the range). 13.18.45.4 GR2: with THROUGH, data-name-1 "defines an alphanumeric group
      *>   item that includes all elementary items starting with data-name-2 ... and concluding with
      *>   data-name-3", so SALIAS is the storage window from SG through S3, the table cells included.
      *>   cite.py: OK  13.18.45.3 3)  (Syntax rules)
      *>   cite.py: OK  13.18.45.4 2)  (General rules)
      *> The window of SALIAS is 3 (SG) + 3 (S2) + 4 (ST: 2 occurrences of S4 + S5) + 8 (GT: 2 occurrences of
      *> GA OCCURS 3 + GB) + 4 (NT: 2 x 2 occurrences of NL) + 2 (SR) + 3 (S3) = 27 characters, in storage
      *> order, so reading it gives c12 def x1y2 uvw4rst5 pqrs gh ijk; the TALIAS window S2 through SR is the
      *> 21 characters from def to gh. MOVE of a 27-character literal to SALIAS (13.18.45.4 GR2 makes it an
      *> alphanumeric item over the window) distributes its characters over every cell, so SRC then holds
      *> ab + that literal. Before the fix each leaf under a table GROUP counted once and the alias was refused
      *> COBOL1655 "the record's leaves do not tile the alias's storage window".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB986A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 S0 PIC X(2) VALUE "ab".
          05 SG.
             10 S1 PIC X VALUE "c".
             10 N1 PIC 9(2) VALUE 12.
          05 S2 PIC X(3) VALUE "def".
          05 ST OCCURS 2.
             10 S4 PIC X.
             10 S5 PIC 9.
          05 GT OCCURS 2.
             10 GA PIC X OCCURS 3.
             10 GB PIC 9.
          05 NT OCCURS 2.
             10 NI OCCURS 2.
                15 NL PIC X.
          05 SR PIC X(2) VALUE "gh".
          05 S3 PIC X(3) VALUE "ijk".
          66 SALIAS RENAMES SG THROUGH S3.
          66 TALIAS RENAMES S2 THROUGH SR.
       PROCEDURE DIVISION.
       M1.
           MOVE "x1" TO ST (1)
           MOVE "y2" TO ST (2)
           MOVE "uvw4" TO GT (1)
           MOVE "rst5" TO GT (2)
           MOVE "pq" TO NT (1)
           MOVE "rs" TO NT (2)
           DISPLAY "[" SALIAS "]"
           DISPLAY "[" TALIAS "]"
           MOVE "Z98UVWa1b2ghi3jkl4mnopQRSTU" TO SALIAS
           DISPLAY SRC
           DISPLAY S4 (2) S5 (2) GA (2 3) NL (2 1)
           GOBACK.
END PROGRAM PB986A.
*>--- test
*> id: pb1283-renames-level-01-record
*> rules: [SR-13.18.45.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR5 - data-name-2 is the level-01 record itself.
      *>   cite.py --check 13.18.45.3 "Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66, 77, or 88" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
       66 X1 RENAMES R.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1283-renames-level-77-item
*> rules: [SR-13.18.45.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR5 (and SR2) - a RENAMES of a level-77 item, which is no record description entry.
      *>   cite.py --check 13.18.45.3 "Neither data-name-2 nor data-name-3 shall refer to an entry that is described with level-number 1, 66, 77, or 88" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 Z PIC X(2) VALUE "ZZ".
       66 X1 RENAMES Z.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: message-tag-refused-renames
*> rules: [SR-13.18.45.3-5, SR-13.18.45.3-8]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 13.18.45.3 SR8: "None of the items within the range, including data-name-2 and
      *> data-name-3, if specified, shall be of class object, message-tag, or pointer, a strongly-typed group item, ..."
      *> (cite.py --check 13.18.45.3 OK, SR 8.) A message tag can sit only at level 1 or under a strongly-typed group
      *> (13.18.60.3 SR14), and SR5 bars a level-1 entry from RENAMES ("Neither data-name-2 nor data-name-3 shall refer to
      *> an entry that is described with level-number 1, 66, 77, or 88." cite.py --check 13.18.45.3 OK, SR 5) while SR8's
      *> own list bars the strong group's members. So every message tag is refused at a RENAMES, and this program draws the
      *> level-1 form (COBOL2740).
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTRENAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       66 RN RENAMES T.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM MTRENAMES.
*>--- test
*> id: pb1283-renames-constant-record
*> rules: [SR-13.18.45.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR6 - both operands within a CONSTANT RECORD.
      *>   cite.py --check 13.18.45.3 "Neither data-name-2 nor data-name-3 shall refer to an entry within a record whose data description entry includes the CONSTANT RECORD clause" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R CONSTANT RECORD.
          05 A PIC X(2) VALUE "AB".
          05 B PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU B.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1284-renames-dynamic-in-range
*> rules: [SR-13.18.45.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1284 — ISO/IEC 1989:2023 §2023:13.18.45.3 SR8: none of the items within the range "shall be ... a
      *> variable-length data item", and §2023:8.5.1.11.1: "The term variable-length data item refers to either a
      *> dynamic-capacity table or a dynamic-length elementary item." D lies between A and C. Before the fix the
      *> alias was tiled over the fixed leaves only and displayed ABCD, silently dropping D's content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 D PIC X DYNAMIC LENGTH.
          05 C PIC X(2) VALUE "CD".
       66 X1 RENAMES A THRU C.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO D.
           DISPLAY "[" X1 "]".
           STOP RUN.
*>--- test
*> id: pb1284-renames-odo-in-range
*> rules: [SR-13.18.45.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1284 — ISO/IEC 1989:2023 §2023:13.18.45.3 SR8: "None of the items within the range, including data-name-2
      *> and data-name-3, if specified, shall be ... an occurs-depending table." T, subordinate to G, is within the
      *> range of both entries (GR1: G and its subordinates; GR2: A through the last item of G). Before the fix
      *> X1 displayed blank and X2 displayed 'AB   ' — a fixed window over storage whose extent is not fixed.
      *> (No edition change to SR8 is recorded in docs/VERSION_CHANGE_REFERENCE.md, so it holds at every edition.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1284RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 R.
          05 A PIC X(2) VALUE "AB".
          05 G.
             10 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       66 X1 RENAMES G.
       66 X2 RENAMES A THRU G.
       PROCEDURE DIVISION.
           DISPLAY "[" X1 "][" X2 "]".
           STOP RUN.
