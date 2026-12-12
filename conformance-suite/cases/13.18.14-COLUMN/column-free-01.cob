*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1220-column-alignment-at-85
*> rules: [FMT-13.18.14.2]
*> portable: unverified
*>---
      *> kb/Work PB1220. The COLUMN clause's LEFT / CENTER / RIGHT alignment phrase (ISO/IEC 1989:2023
      *> 13.18.14.2 Format 1, 13.18.14.4 GR6) is a COBOL-2002 form (construct report-multi-column-2002): the
      *> COBOL-85 COLUMN clause is COLUMN NUMBER IS integer-1 alone, so COLUMN CENTER 5 is COBOL0900 at
      *> --std 85. The positive twin is conformance:cases/13.18.14-COLUMN/pb1220_column_alignment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1220N8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1220-85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN CENTER 5 PIC XXX VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: rw_present_when
*> rules: [GR-13.18.14.4-12, GR-13.18.41.1-1, GR-13.18.41.4-1, GR-13.18.41.4-2, FMT-13.18.41.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.41 Format 1 (report-group PRESENT WHEN, 2002) +
      *> §2023:13.18.64 (report-group VARYING, 2002) + the §2023:13.18.14 multiple
      *> COLUMN clause. Conditions are evaluated once per presentation,
      *> BEFORE any LINE processing (§2023:13.18.41.4 GR2); a false condition
      *> processes the entry "as though [it] were omitted" (GR2b):
      *> an absent LINE prints nothing and the NEXT relative line
      *> re-anchors on LINE-COUNTER (the collapse — presentation 2's
      *> TAIL lands directly under ROW-2); an absent printable item
      *> leaves its columns as spaces. The VARYING counter takes FROM
      *> at the first COLUMN repetition (§2023:13.18.64.4 GR3a — re-evaluated
      *> per presentation: FROM WS-SEQ), then += BY per repetition
      *> (GR3b), and is the SOURCE item (GR4 NOTE). Placement:
      *> §2023:13.18.35.4 GR5b.3 (first body line on the page → FIRST
      *> DETAIL) / GR7 (subsequent relative lines → LINE-COUNTER + n).
      *> PLACEMENT (kb/Work PB484). The report's FIRST printed line is the first line of the file:
      *> a line number IS a page line number (ISO 13.18.35.4 GR6 - "the report's LINE-COUNTER is set
      *> equal to that line number and the line is now printed on the page at that vertical location"),
      *> and GR7's "Any unoccupied lines on the page result in a blank line" fixes the blanks above it.
      *> Here the page heading's LINE 1 is absolute, so GR5 a) prints PRESENT-WHEN on line 1 - the first
      *> line of the file, with nothing above it - and the first body group takes FIRST DETAIL 2 (GR5 b) 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPWP10RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "rwpw-p10rp.rpt".
           SELECT RBACK ASSIGN TO "rwpw-p10rp.rpt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-PW.
       FD RBACK.
       01 RB-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01 WS-SEQ  PIC 9 VALUE 0.
       01 WS-FLAG PIC 9 VALUE 0.
       01 WS-EOF  PIC 9 VALUE 0.
       REPORT SECTION.
       RD R-PW PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15.
       01 TYPE PH.
          02 LINE 1.
             03 COLUMN 1 PIC X(12) VALUE "PRESENT-WHEN".
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(4) VALUE "ROW-".
             03 COLUMN 5 PIC 9 SOURCE IS WS-SEQ.
             03 COLUMN 8 PIC X(3) VALUE "OPT"
                PRESENT WHEN WS-FLAG = 1.
             03 COLUMNS ARE 12 16 20 PIC Z9 SOURCE IS RV-IDX
                VARYING RV-IDX FROM WS-SEQ BY 2.
          02 LINE PLUS 1 PRESENT WHEN WS-FLAG = 1.
             03 COLUMN 1 PIC X(9) VALUE "EXTRA-ROW".
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(4) VALUE "TAIL".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-PW.
           MOVE 1 TO WS-SEQ.
           MOVE 1 TO WS-FLAG.
           GENERATE DET-A.
           MOVE 2 TO WS-SEQ.
           MOVE 0 TO WS-FLAG.
           GENERATE DET-A.
           TERMINATE R-PW.
           CLOSE RPT.
           OPEN INPUT RBACK.
           PERFORM UNTIL WS-EOF = 1
               READ RBACK
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "L=" RB-REC
               END-READ
           END-PERFORM.
           CLOSE RBACK.
           GOBACK.
END PROGRAM RWPWP10RP.
*>--- test
*> id: pb541_report_national_item
*> rules: [GR-13.18.14.4-2, SR-13.18.60.3-7, DOC-A.1-160]
*> accept: [2002]
*> portable: unverified
*>---
      *> ⛔ A REPORT GROUP ITEM MAY BE NATIONAL, AND A USAGE CLAUSE ON A REPORT GROUP ENTRY IS NOT SCENERY
      *> (kb/Work PB541). ISO/IEC 1989:2023 §2023:13.18.60.3 SR7 names TWO admitted phrases: "Only the DISPLAY or
      *> NATIONAL phrase may be specified in any USAGE clause associated with a report group item." The gate
      *> this golden replaces tested `usage is not DISPLAY` — one alternative narrower than the rule — so every
      *> NATIONAL report item was refused at 2002, 2014 and 2023 under a §2023:13.15 citation that says nothing of
      *> the kind (the nearest real text, §2023:13.18.14.4 GR3, is about the column/character correspondence).
      *>
      *> THREE WAYS AN ENTRY ARRIVES AT ITS USAGE, and SR7 admits all three here:
      *>
      *> LINE 1 — the entry's OWN clause. `USAGE NATIONAL` written on the printable entry itself, beside a
      *>   plain DISPLAY entry on the same line: SR7's two alternatives, coexisting. The national item's image
      *>   occupies one COLUMN per character — §2023:13.18.14.4 GR9 advances the horizontal counter by the item's
      *>   size — so WXYZ fills columns 1-4 and the DISPLAY item at COLUMN 6 lands after one blank column.
      *>
      *> LINE 2 — INHERITED from the group entry above it. §2023:13.18.60.4 GR1: "If the USAGE clause is specified
      *>   or implied at a group level, it applies only to each elementary item in the group." The 03 entry
      *>   carries USAGE NATIONAL and prints nothing itself; its subordinate 05 has no USAGE clause and is a
      *>   national item because of GR1. Before this, a USAGE clause on a report GROUP entry was captured and
      *>   then silently DISCARDED — `03 USAGE COMP.` over a printable item compiled and ran, which is the
      *>   complement pinned by conformance:cases/13.15-Report-group-description/pb541-report-usage-comp.
      *>
      *> LINE 3 — IMPLIED by the picture character-string. §2023:13.18.60.4 GR8 speaks of "the implicit or explicit
      *>   USAGE NATIONAL clause", and §2023:13.18.40.3 makes a picture of all N symbols a national item, so this
      *>   entry is national with no USAGE clause anywhere. It is the arm a screen written over the USAGE
      *>   CLAUSE alone would miss, which is why the rule is asked once more of the usage the entry settles on.
      *>
      *> EDITION. National data is a COBOL-2002 introduction (§2023:8.5.2.10, National category), so 2002 is the
      *> introducing edition for a NATIONAL report item and conformance:cases/13.18.60-USAGE/pb541-report-national-at-85
      *> is the negative below it. The behaviour does not differ across 2002/2014/2023, so there is one copy.
      *>
      *> THE READ-BACK IS BYTE-WISE because ORGANIZATION LINE SEQUENTIAL is gated at 2023 in this compiler; a
      *> one-character record on a second SELECT over the same file reassembles each line at any edition. The
      *> national characters here are all in the 7-bit range on purpose: the print stream maps a character
      *> above it to '?' (SequentialConnector.PrintSafe, the implementor-defined print encoding the NIST golden
      *> corpus pins), which is a separate question from the one SR7 answers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB541RNI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb541rni.txt".
           SELECT CHK ASSIGN TO "pb541rni.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WN1     PIC N(4)  VALUE N"WXYZ".
       01  WN2     PIC N(3)  VALUE N"PQR".
       01  WN3     PIC N(2)  VALUE N"MN".
       REPORT SECTION.
       RD  R-N PAGE LIMIT IS 10 LINES.
       01  DET-N TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC N(4) USAGE NATIONAL SOURCE WN1.
               03  COLUMN 6 PIC X(3) VALUE "ABC".
           02  LINE PLUS 1.
               03  USAGE NATIONAL.
                   04  COLUMN 1 PIC N(3) SOURCE WN2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC N(2) SOURCE WN3.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N.
           GENERATE DET-N.
           TERMINATE R-N.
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
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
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
END PROGRAM PB541RNI.
*>--- test
*> id: pb1059_page_width_only
*> rules: [GR-13.18.14.4-5, SR-13.18.39.3-2, GR-13.18.39.4-5, FMT-13.18.39.2]
*> accept: [2002]
*> portable: unverified
*>---
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059O.
      *> kb/Work PB1059 - ISO 13.18.39.2: integer-2 may be written WITHOUT
      *> integer-1: `PAGE integer-2 {COLS | COLUMNS}` is the second shape of the
      *> brace group (the first being integer-1 alone).
      *>   cite.py: OK  13.18.39.2  (General format)
      *> 13.18.39.3 SR2: "Either integer-1 or integer-2 or both shall be
      *> specified."
      *>   cite.py: OK  13.18.39.3 2)  (Syntax rules)
      *> 13.18.39.4 GR2 a): "If integer-1 is not specified, the report
      *> consists of a single page of indefinite length."
      *>   cite.py: OK  13.18.39.4 2) a)  (General rules)
      *> 13.18.14.4 GR5: past the page width the line is truncated and
      *> EC-REPORT-PAGE-WIDTH is set to exist (cite.py: OK  13.18.14.4 5)).
      *> DERIVATION: `PAGE 8 COLS` gives the report a page width of 8 and NO
      *> page limit, so the report is unpaged: relative LINE clauses only, and
      *> the two detail lines land on consecutive lines of one page. 13.18.14.3
      *> SR8 b) bars an ABSOLUTE item from ending past the width, and SR8 c)
      *> bars relative items at the end of a line from doing so "unless each
      *> of them is subject to a different PRESENT WHEN clause, in which case
      *> this rule applies only to the largest of them" (cite.py: OK
      *> 13.18.14.3 8) c)), so the first line has two relative items under
      *> different clauses that each fit alone and do not together: item A
      *> (COLUMN PLUS 1, four wide) is columns 1-4; item B (COLUMN PLUS 2,
      *> four wide) starts at 4 + 2 = 6 and ends at 9, past 8 (alone it would
      *> be columns 2-5): truncated to columns 6-8, so the line is "ABCD", a
      *> space, then "WXY"; the exception is set. The second line's item at
      *> COLUMN 1 is two wide and fits: "OK".
      *> The read-back numbers each physical line and prints its first 10
      *> bytes.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1059O.TXT".
           SELECT CHK ASSIGN TO "PB1059O.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-ON   PIC 9     VALUE 1.
       01  WS-TWO  PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE 8 COLS.
       01  D1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN PLUS 1 PIC X(4) VALUE "ABCD"
                   PRESENT WHEN WS-ON = 1.
               03  COLUMN PLUS 2 PIC X(4) VALUE "WXYZ"
                   PRESENT WHEN WS-TWO = 1.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           DISPLAY "EC=" FUNCTION EXCEPTION-STATUS.
           TERMINATE R.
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
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:10) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1059O.
*>--- test
*> id: pb1220-column-alignment-left-of-line
*> rules: [GR-13.18.14.4-6]
*> portable: unverified
*>---
      *> kb/Work PB1220. ISO/IEC 1989:2023 13.18.14.4 GR6 c): "If RIGHT is specified, integer-1 is the
      *> rightmost column of the printable item. The leftmost column of the printable item is integer-1 -
      *> printable-size + 1." (cite.py OK). COLUMN RIGHT 2 over PIC XXX puts the leftmost column at
      *> 2 - 3 + 1 = 0, before the first column of a line (COBOL2712; the standard states no outcome,
      *> docs/CONFORMANCE.md section 3 "COLUMN alignment").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1220NL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1220-left.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN RIGHT 2 PIC XXX VALUE "RRR".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb1222-multiple-column-not-increasing
*> rules: [SR-13.18.14.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR10 b): "All the occurrences of integer-1 shall be in increasing order of magnitude."
      *> cite.py: OK  13.18.14.3 10) b)  (Syntax rules)
      *> A multiple COLUMN clause (more than one operand, SR10) with the integers 20 and 10. SR10 has no PRESENT WHEN excuse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222MULTIPLECOLUMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222MULTIPLECOLUMN.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 20 10 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-multiple-column-with-occurs
*> rules: [SR-13.18.14.3-10]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR10 a): "No OCCURS clause shall be specified in the same entry."
      *> cite.py: OK  13.18.14.3 10) a)  (Syntax rules)
      *> A multiple COLUMN clause and an OCCURS clause in one entry. The binder compounded the two repetition vehicles and
      *> printed four items; the LINE twin (13.18.35.3 SR10 d) was already refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222MULTIPLECOLUMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222MULTIPLECOLUMN.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 5 10 PIC X VALUE "A" OCCURS 2 STEP 20.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb951_relative_sign_synonyms
*> rules: [SR-13.18.14.3-2, GR-13.18.14.4-7, GR-13.18.14.4-8, GR-13.18.14.4-9, GR-13.18.14.4-10, SR-13.18.35.3-1, SR-13.18.37.3-2, SR-13.18.37.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> PLUS AND + ARE ONE OPERATOR IN EVERY REPORT-WRITER RELATIVE OPERAND (kb/Work PB951). The grammar
      *> admitted only the WORD, so `LINE + 1` and `COLUMN + 2` were a bare COBOL0001 "unexpected '+'".
      *>
      *> THE RULES — the same sentence, printed at each clause:
      *> §2023:13.18.35.3 SR1 (LINE)        — "PLUS and + are synonyms."
      *> §2023:13.18.14.3 SR2 (COLUMN)      — "PLUS and + are synonyms."
      *> §2023:13.18.37.3 SR2 (NEXT GROUP)  — "PLUS and + are synonyms."
      *> A synonym is an IDENTITY claim, so DE-W (every relative operand spelled PLUS) and DE-S (every one
      *> spelled +) must print identical lines at identical distances. This golden runs at 2002 because the
      *> relative COLUMN operand is a 2002 addition (construct report-multi-column-2002).
      *>
      *> DERIVATION. The report is not divided into pages (§2023:13.18.39.4 GR2a), so §2023:13.18.35.4 GR5c
      *> places a body group's first relative line at LINE-COUNTER + integer-2, GR7 b) every later one the
      *> same way, and §2023:13.18.37.4 GR4b adds the NEXT GROUP integer-2 to LINE-COUNTER after the group
      *> (an unpaged report has no FOOTING region to clamp it against).
      *> §2023:13.18.14.4 GR7-GR9: the horizontal counter is zero at the start of a line, a relative COLUMN's
      *> leftmost position is the counter + integer-2, and the counter becomes the item's rightmost column.
      *>   GENERATE DE-W: line 0 + 1 = 1: "W" at column 1 (counter 1), then PLUS 2 -> 1 + 2 = 3 "XY";
      *>                  line 1 + 1 = 2: "Z" at column 0 + 2 = 2. NEXT GROUP PLUS 2: LC 2 + 2 = 4.
      *>   GENERATE DE-S: line 4 + 1 = 5 ("S", "XY" at 3), line 6 ("Z" at 2). LC 6 + 2 = 8.
      *>   GENERATE DE-W: line 9 and line 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB951RSS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb951rss.txt".
           SELECT CHK ASSIGN TO "pb951rss.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-PS.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-PS.
       01  DE-W TYPE DE NEXT GROUP PLUS 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "W".
               03  COLUMN PLUS 2 PIC XX VALUE "XY".
           02  LINE PLUS 1.
               03  COLUMN PLUS 2 PIC X VALUE "Z".
       01  DE-S TYPE DE NEXT GROUP + 2.
           02  LINE + 1.
               03  COLUMN 1 PIC X VALUE "S".
               03  COLUMN + 2 PIC XX VALUE "XY".
           02  LINE + 1.
               03  COLUMN + 2 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-PS.
           GENERATE DE-W.
           GENERATE DE-S.
           GENERATE DE-W.
           TERMINATE R-PS.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:5) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB951RSS.
*>--- test
*> id: pb1059-column-beyond-page-width
*> rules: [SR-13.18.14.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1059 - ISO 13.18.14.3 SR6: "Neither integer-1 nor integer-2
      *> shall exceed the page width."
      *>   cite.py: OK  13.18.14.3 6)  (Syntax rules)
      *> 13.18.39.4 GR2 b): integer-2 of the PAGE clause is the page width.
      *> The page width here is 20 (`PAGE LIMIT IS 10 LINES 20 COLUMNS`) and the
      *> COLUMN clause's integer-1 is 25, so the program breaks SR6 - at COMPILE
      *> time, because the operand is a written integer. (The run-time twin for
      *> a line whose FINAL column passes the width is EC-REPORT-PAGE-WIDTH,
      *> 13.18.14.4 GR5.)
      *> No edition changes the rule, so all four reject, with COBOL2710.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES 20 COLUMNS.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 25 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1059-column-beyond-assumed-page-width
*> rules: [SR-13.18.14.3-6, GR-13.18.39.4-5]
*> portable: unverified
*>---
      *> kb/Work PB1059 - ISO 13.18.39.4 GR5: "If integer-2 is omitted, a value
      *> of 999 is assumed for the page width."
      *>   cite.py: OK  13.18.39.4 5)  (General rules)
      *> 13.18.14.3 SR6: "Neither integer-1 nor integer-2 shall exceed the page
      *> width."
      *>   cite.py: OK  13.18.14.3 6)  (Syntax rules)
      *> This PAGE clause omits integer-2, so the page width is the assumed 999
      *> and the COLUMN clause's integer-1 of 1000 exceeds it. The width was a
      *> run-time constant with no compile-time reader, so the program
      *> compiled.
      *> No edition changes the rule, so all four reject, with COBOL2710.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1000 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1222-column-out-of-order
*> rules: [SR-13.18.14.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR7: "Within a given report line, any two or more absolute items defined using column
      *> numbers that are not in increasing numerical order shall be subject to a different PRESENT WHEN clause."
      *> cite.py: OK  13.18.14.3 7)  (Syntax rules)
      *> COLUMN 20 then COLUMN 10, neither subject to a PRESENT WHEN clause. The report printed B at 10 and A at 20.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222COLUMNOUTOFORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222COLUMNOUTOFORD.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 20 PIC X VALUE "A".
           03  COLUMN 10 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-column-overlap
*> rules: [SR-13.18.14.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR8 a): "If any two or more items overlap each other, they shall each be subject to a
      *> different PRESENT WHEN clause."   cite.py: OK  13.18.14.3 8) a)  (Syntax rules)
      *> The first item occupies columns 1-5, the second 3-4; they are in increasing order (SR7 is satisfied) and overlap.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222COLUMNOVERLAP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222COLUMNOVERLAP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(5) VALUE "AAAAA".
           03  COLUMN 3 PIC X(2) VALUE "BB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
