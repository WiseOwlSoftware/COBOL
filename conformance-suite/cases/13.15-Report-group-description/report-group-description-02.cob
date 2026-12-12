      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5316-level-49-format-2
      *> rules: [SR-13.15.3-3]
      *>---
      *> kb/Work PB5316 - 1985:XIII.3.9.3 SR3: "In format 2 the level-
      *> number may be any integer from 02 to 48 inclusive" (cite.py:
      *> OK). The level 49 entry below has no PICTURE clause and none of
      *> the clauses of a format 3 entry, so it is a format 2 entry at
      *> level 49, refused at COBOL-85 (COBOL2247). Its legal side, a
      *> format 3 entry at level 49, is
      *> pb5316_level_49_format_3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5316C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5316C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           49  LINE PLUS 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5316_level_49_format_3
      *> rules: [SR-13.15.3-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5316 - 1985:XIII.3.9.3 SR3: "In format 2 the level-
      *> number may be any integer from 02 to 48 inclusive. In format 3
      *> the level-number may be any integer from 02 to 49 inclusive."
      *> (cite.py: OK). The group below is a format 1 entry, a format 2
      *> entry at level 48 (its LINE clause) and a format 3 entry at level
      *> 49 (PICTURE, COLUMN, SOURCE), each at a level SR3 admits, so it
      *> compiles at every edition (2023: 13.15.3 SR3, 1 through 49).
      *> DERIVATION: WS-A = -3 under PIC S99 SIGN LEADING SEPARATE at
      *> column 1 prints `-03`. The read-back is byte-wise (see
      *> pb1292_source_forms_85). The refusals are
      *> pb5316-level-01-format-3-clauses and pb5316-level-49-format-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5316D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5316d.txt".
           SELECT CHK ASSIGN TO "pb5316d.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-A PIC S99 VALUE -3.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  DL TYPE IS DETAIL.
           48  LINE PLUS 1.
               49  COLUMN 1 PIC S99 SIGN LEADING SEPARATE
                   SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5316D.
      *>--- test
      *> id: pb5426-four-hierarchic-levels
      *> rules: [SR-13.15.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5426 - 1985:XIII.3.9.3 SR4: "A description of a report group may consist of one, two, or three hierarchic
      *> levels" and b. "Both format 2 and format 3 entries may be immediately subordinate to a format 1 entry." (cite.py: OK).
      *> `03  G2` has no PICTURE clause and none of the clauses of a format 3 entry, so it is a format 2 entry, immediately
      *> subordinate to `02  G1`, another format 2 entry: four levels. COBOL-2002 and later allow any depth (13.15.3 SR3).
      *> conformance:pb5426-four-hierarchic-levels-legal is the legal side from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5426FL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5426FL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           02  G1 LINE PLUS 1.
               03  G2.
                   04  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 5 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5426-four-hierarchic-levels-legal
      *> rules: [SR-13.15.3-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5426 - 1985:XIII.3.9.3 SR4 limits a report group to "one, two, or three hierarchic levels" (cite.py: OK).
      *> COBOL-2002 and later have one entry format and no depth limit: 13.15.3 SR3 lets the level-number be "any integer from
      *> 1 through 49". The detail group of four levels compiles and runs: "DONE".
      *> conformance:pb5426-four-hierarchic-levels is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5426FG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5426FG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           02  G1 LINE PLUS 1.
               03  G2.
                   04  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 5 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5426FG.
      *>--- test
      *> id: pb485-level-66-report-group
      *> rules: [SR-13.15.3-3, SR-13.18.33.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.33.3 SR4: "Report group description entries that are
      *> subordinate to an RD entry shall have level-numbers with the
      *> values 1 through 49." The report arm admits NO special level at
      *> all -- not 66, not 77, not 88 -- so a 66 entry that SR5 would
      *> welcome in working-storage is illegal here. reportGroupEntry is
      *> a distinct grammar rule from dataDescriptionEntry and reaches a
      *> distinct binder, which is why the screen sits on the levelNumber
      *> node all four arms share. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb485n4.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-BAD.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 99 VALUE 7.
       REPORT SECTION.
       RD  R-BAD PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE IS WS-AMT.
       66  R-BAD-LEVEL.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT
           INITIATE R-BAD
           GENERATE DET-A
           TERMINATE R-BAD
           CLOSE RPT
           STOP RUN.
      *>--- test
      *> id: pb1288_report_entry_placement
      *> rules: [SR-13.15.3-5, SR-13.15.3-9, SR-13.15.3-12, GR-13.15.4-2, SR-13.18.14.3-3]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1288 + PB1224 - the LEGAL side of ISO 13.15.3 SR5, SR9 and SR12 and of 13.15.4 GR2's BLANK WHEN ZERO and
      *> JUSTIFIED subject rules; conformance:negative/pb1288-* and pb1224-* are the refused side.
      *> SR5: "The TYPE clause may be specified only in a level 1 entry and shall be specified in every level 1 entry."
      *>   cite.py: OK  13.15.3 5)  (Syntax rules)
      *> SR9: "Every elementary entry with a COLUMN clause but no LINE clause shall be subordinate to an entry with a LINE clause."
      *>   cite.py: OK  13.15.3 9)  (Syntax rules)
      *> SR12: "A PICTURE clause shall be specified in every elementary entry that has a SOURCE or SUM clause."
      *>   cite.py: OK  13.15.3 12)  (Syntax rules)
      *> 13.18.8.3 SR1: BLANK WHEN ZERO "may be specified only for an elementary item described by its picture character-string as
      *>   category numeric-edited or as numeric without the picture symbol 'S'."   cite.py: OK  13.18.8.3 1)  (Syntax rules)
      *> 13.18.32.3 SR3: JUSTIFIED "may be specified only for a data item whose category is alphabetic, alphanumeric, boolean, or
      *>   national."   cite.py: OK  13.18.32.3 3)  (Syntax rules)
      *> Nothing here is newer than COBOL-85: the report writer's entry rules are the same at every edition.
      *> DERIVATION. One detail group D1 of two lines; the report is paged (PAGE LIMIT 20), so the first body group's first line
      *> is the FIRST DETAIL integer, 1 (13.18.35.4 GR5 b 3; the 13.18.39.4 GR3 defaults make it HEADING = 1).
      *>   Line 1 (03 LINE PLUS 1): the COLUMN entries are subordinate to it. COLUMN 1 prints WA = "A". UNP is an elementary
      *>   SOURCE entry with a PICTURE and no COLUMN: SR12 is satisfied and 13.18.53.4 GR3 makes it print nothing. COLUMN 3 is
      *>   PIC 99 BLANK WHEN ZERO over WZ = 0: two spaces. COLUMN 6 is PIC X(4) JUSTIFIED RIGHT over WB = "ab": "  ab" in columns
      *>   6-9. The line is "A", six spaces (columns 2-7), then "ab".
      *>   Line 2 (03 LINE PLUS 1 COLUMN 2 ...): LINE and COLUMN in ONE entry satisfy SR9 by the entry's own LINE clause: " L".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1288P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1288P.TXT".
           SELECT CHK ASSIGN TO "PB1288P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC XX VALUE "ab".
       01  WN PIC 9 VALUE 7.
       01  WZ PIC 99 VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X SOURCE WA.
               05  UNP PIC 9 SOURCE WN.
               05  COLUMN 3 PIC 99 BLANK WHEN ZERO SOURCE WZ.
               05  COLUMN 6 PIC X(4) JUSTIFIED RIGHT SOURCE WB.
           03  LINE PLUS 1 COLUMN 2 PIC X VALUE "L".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:10) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1288P.
      *>--- test
      *> id: pb565-report-line-in-line
      *> rules: [SR-13.15.3-8, SR-13.18.35.3-4]
      *> portable: unverified
      *>---
      *> ⛔ A LINE CLAUSE MAY NOT NEST INSIDE A LINE CLAUSE (kb/Work PB565). ISO/IEC 1989:2023 §2023:13.18.35.3 SR4:
      *> "Within a given report group description entry, an entry that contains a LINE clause shall not have a
      *> subordinate entry that also contains a LINE clause."
      *>
      *> The rule is what makes §2023:13.18.38.4 GR10's vertical pair exhaustive rather than overlapping: GR10c is "the
      *> entry also contains a relative LINE clause" and GR10d is "the entry is a group entry having subordinate
      *> entries with relative LINE clauses", and SR4 guarantees an entry is at most one of the two. Without it a
      *> repeating entry could carry a LINE clause AND have subordinate ones, and §2023:13.18.38.4 GR12's "integer-3 lines
      *> vertically beneath the preceding occurrence" would have two different lines to measure from.
      *>
      *> It is a rule of EVERY edition — the single-operand LINE clause is COBOL-85 syntax — so this program is
      *> rejected at all four, on COBOL2199, the LINE clause syntax-rule family. Deleting the inner LINE clause
      *> makes it conforming: one report line at LINE-COUNTER + 1 carrying N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB565LIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb565lil.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-LIL.
       REPORT SECTION.
       RD  R-LIL PAGE LIMIT IS 20 LINES.
       01  D-LIL TYPE DE.
           03  LINE PLUS 1.
               05  LINE PLUS 1.
                   07  COLUMN 1 PIC X(1) VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-LIL.
           GENERATE D-LIL.
           TERMINATE R-LIL.
           CLOSE RPT.
           STOP RUN.
