*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1283-renames-after-77
*> rules: [GR-8.5.1.3.2-1, SR-13.18.45.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR2 - a RENAMES entry after a level-77 item has no associated record description entry.
      *>   cite.py --check 13.18.45.3 "All RENAMES entries referring to data items within a given record shall immediately follow the last data description entry" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 Z PIC X(2) VALUE "ZZ".
       66 X1 RENAMES Z.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1283-renames-entry-mid-record
*> rules: [GR-8.5.1.3.2-1, SR-13.18.45.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1283 - SR2 - a data description entry follows the record's RENAMES entries.
      *>   cite.py --check 13.18.45.3 "All RENAMES entries referring to data items within a given record shall immediately follow the last data description entry" -> OK
      *> COBOL2740 (renames-entry-rule). The positive twin is conformance/85/pb1283_renames_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2) VALUE "AB".
       66 X1 RENAMES A.
          05 B PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1246-unequal-sibling-levels
*> rules: [GR-8.5.1.3.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1246 - ISO 8.5.1.3.2 (cite.py OK): "All items that are immediately subordinate to a given group item shall be described using numerically equal
      *> level-numbers greater than the level-number used to describe that group item."  A (05) and B (03) are both immediately subordinate to G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246UNEQUALSIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X VALUE "A".
           03  B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A B.
           STOP RUN.
*>--- test
*> id: pb1954-report-unequal-line-levels
*> rules: [GR-8.5.1.3.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1954 - ISO 8.5.1.3.2 (cite.py OK): "All items that are immediately subordinate to a given group item
      *> shall be described using numerically equal level-numbers greater than the level-number used to describe that
      *> group item." The two LINE entries (05, 03) are both immediately subordinate to the level-01 report group
      *> entry D (ISO 13.18.33.1, cite.py OK: the same level-number hierarchy as a data description entry). Before the
      *> fix this compiled clean and printed two lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB1954RPTLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "w37bpb1954b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D TYPE DE.
           05  LINE PLUS 1.
               07  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1.
               07  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1954-report-unequal-sibling-levels
*> rules: [GR-8.5.1.3.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1954 - ISO 8.5.1.3.2 (cite.py OK): "All items that are immediately subordinate to a given group item
      *> shall be described using numerically equal level-numbers greater than the level-number used to describe that
      *> group item." ISO 13.18.33.1 (cite.py OK): level numbers 1 through 49 indicate position "within the hierarchical
      *> structure described by a data description entry, a report group description entry, or a screen description
      *> entry", so the rule governs report groups too. The two COLUMN entries (05, 04) are both immediately
      *> subordinate to G (03). Before the fix this compiled clean and printed "A B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W37BPB1954RPTSIB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "w37bpb1954a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D TYPE DE LINE PLUS 1.
           03  G.
               05  COLUMN 1 PIC X VALUE "A".
               04  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1246-subdivided-level-77
*> rules: [GR-8.5.1.3.2-2, GR-8.5.1.3.2-3]
*> portable: unverified
*>---
      *> kb/Work PB1246 - ISO 8.5.1.3.2 3) (cite.py OK): noncontiguous data items "are not subdivisions of other items, and are not themselves subdivided", and have the level-number 77;
      *> a level 2-49 entry after a level-77 item therefore has no record to belong to and opens none (13.11.1: the first entry of a record description is level 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246SUBDIV77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  X PIC X VALUE "X".
           05  Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X Y.
           STOP RUN.
*>--- test
*> id: pb485-level-77-file-section
*> rules: [GR-8.5.1.3.2-2, SR-13.18.33.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.33.3 SR2: "Data description entries subordinate to a
      *> FD or SD entry shall have level-numbers with the values 66, 88,
      *> or 1 through 49." 77 is ABSENT from that set and present in SR5's
      *> -- the sets are NOT the same set, which is why the screen is
      *> section-keyed. 13.18.33.4 GR2a is the reason: level-number 77
      *> identifies NONCONTIGUOUS working storage, local storage and
      *> linkage items, and a record area has no such thing.
      *> This case is the witness that a single flat "1-49, 66, 77 or 88"
      *> test -- the shape the legacy engine's CBL0815 message states --
      *> would ACCEPT: it is the arm a section-blind screen gets wrong.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb485n3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       77  F-BAD PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb1246-section-first-entry-not-level-1
*> rules: [GR-8.5.1.3.2-3, GR-13.18.33.4-1, FMT-13.5.2]
*> portable: unverified
*>---
      *> kb/Work PB1246 - ISO 13.11.1: "A record description entry consists of a set of data description entries, the first of which shall have level-number 1".
      *> cite.py: OK  13.11.1 (General).  13.18.33.4 GR1: "The level-number 1 identifies the first entry in each record description, type declaration, or report group."
      *> Here the working-storage section's first entry is level 05, so it opens no record; before the screen it rooted silently and the program ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB1246FIRSTNOTONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       05  A PIC X VALUE "A".
       05  B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A B.
           STOP RUN.
