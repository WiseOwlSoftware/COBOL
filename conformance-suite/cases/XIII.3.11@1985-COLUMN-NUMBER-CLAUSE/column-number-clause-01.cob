      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_11_2
      *> rules: [1985-FMT-XIII.3.11.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.11.2 (THE COLUMN NUMBER CLAUSE). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1547 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       77  WS-COL PIC 99 VALUE 5.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS WS-COL PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf09_05
      *> rules: [1985-GR-XIII.3.11.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.11.4 GR1 - an entry with a COLUMN NUMBER clause is
      *> presented on the print line (the object of its SOURCE or VALUE
      *> clause, or its sum counter); an entry without one is not
      *> presented.
      *>   cite.py: OK  §1985:XIII.3.11.4 GR1 "The absence of a COLUMN
      *>     NUMBER clause indicates that the entry is not to be
      *>     presented on a print line"
      *> Table 1 of §1985:XIII.3.9.3 SR11 permits SOURCE and SUM entries
      *> without COLUMN; SR10 e requires COLUMN with VALUE.
      *> DERIVATION. DE-1 presents ABC (column 1) and WS-K (column 5);
      *> the SOURCE WS-HID entry has no COLUMN and is not presented:
      *> "ABC 3", "ABC 4" (column 4 is a space supplied by the RWCS,
      *> GR3). CF-F's TOT sums WS-K (7) without COLUMN and is not
      *> presented; the SOURCE TOT entry at column 5 and the SUM entry
      *> at column 8 are: "TOT=07 07". Fails with HIDE or an extra 07 on
      *> a line if an entry without COLUMN is presented, or with a
      *> missing value if a COLUMN entry is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0905.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf0905.txt".
           SELECT CHK ASSIGN TO "g85bf0905.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-HID  PIC X(4)  VALUE "HIDE".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "ABC".
               03  PIC X(4) SOURCE WS-HID.
               03  COLUMN 5 PIC 9 SOURCE WS-K.
       01  CF-F TYPE CF FINAL.
           02  LINE PLUS 1.
               03  TOT PIC 99 SUM WS-K.
               03  COLUMN 1 PIC X(4) VALUE "TOT=".
               03  COLUMN 5 PIC 99 SOURCE TOT.
               03  COLUMN 8 PIC 99 SUM WS-K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 3 TO WS-K.
           GENERATE DE-1.
           MOVE 4 TO WS-K.
           GENERATE DE-1.
           TERMINATE R-1.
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
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   IF WS-I NOT > 20
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85BF0905.
      *>--- test
      *> id: 1985-GR-XIII_3_11_4-2
      *> rules: [1985-GR-XIII.3.11.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.11.4 GR2 (THE COLUMN NUMBER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTFILE.
           SELECT CHK-FILE ASSIGN TO RPTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       FD  CHK-FILE.
       01  CHK-REC                 PIC X(20).
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 5  PIC XXX VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE RPT-FILE.
           OPEN INPUT CHK-FILE.
           READ CHK-FILE AT END DISPLAY "NO RECORD".
           IF CHK-REC (1:4) = SPACES AND CHK-REC (5:3) = "ABC"
               DISPLAY "COLUMN 5 OK"
           ELSE
               DISPLAY "COLUMN WRONG".
           CLOSE CHK-FILE.
           EXIT PROGRAM.
       END PROGRAM COLTEST.
      *>--- test
      *> id: g85_f30_01
      *> rules: [1985-GR-XIII.3.11.4-2, 1985-GR-XIII.3.11.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.11.4 GR2 - integer-1 is the column of the leftmost
      *> character of the printable item; §1985:XIII.3.11.4 GR4 - column 1
      *> is the leftmost position of the print line.
      * Three printable items at COLUMN 3 (PIC XXX "ABC"), COLUMN 8
      * (PIC XX "DE") and COLUMN 11 (PIC X SOURCE WS-C = "Z") in one
      * detail line of a report with no PAGE clause.  The report file
      * is read back byte by byte and the first 12 positions of each
      * non-empty line are DISPLAYed between brackets.
      * DERIVATION: GR4 numbers positions from 1; GR2 puts A at 3, B 4,
      * C 5, D at 8, E 9, Z at 11; GR3 supplies spaces at 1-2, 6-7, 10
      * and 12  =>  [  ABC  DE Z ]   and one line only.
      * A leg fails if an item is placed one off (0-based column, right
      * alignment) or a gap is not filled with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3001.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3001.RPT".
           SELECT CHK ASSIGN TO "G85F3001.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-C    PIC X     VALUE "Z".
       REPORT SECTION.
       RD  R1.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 3  PIC XXX VALUE "ABC".
           05  COLUMN NUMBER IS 8  PIC XX  VALUE "DE".
           05  COLUMN NUMBER IS 11 PIC X   SOURCE WS-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:12) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3001.
      *>--- test
      *> id: pb6024_column_past_999_accepted_85
      *> rules: [1985-GR-XIII.3.11.4-2, 1985-GR-XIII.3.2.4-2]
      *> accept: [85]
      *> output-file: {name: pb6024a.txt, expected: pb6024_column_past_999_accepted_85.exp}
      *>---
      *> kb/Work PB6024. ANSI X3.23-1985 gives a report no page width:
      *> the PAGE clause (1985:XIII.3.8.2) prints no width phrase, and
      *> the COLUMN NUMBER clause (1985:XIII.3.11.2) is "COLUMN NUMBER
      *> IS integer-1" with no bound on integer-1 in its syntax rules.
      *> 1985:XIII.3.11.4 GR2: "Integer-1 specifies the column number
      *> of the leftmost character position of the printable item."
      *> 1985:XIII.3.2.4 GR2: "The report writer logical record
      *> structure of the file associated with file-name-1 is defined
      *> by the implementor." With no RECORD clause WiseOwl's record is
      *> the widest line (docs/CONFORMANCE.md, Annex A.1 item 159).
      *> The 999 columns COBOL-2002 assumes (2002 13.16.37.3 GR5) are
      *> not a 1985 bound, so the program is legal at 85.
      *> DERIVATION. No PAGE clause: one page of indefinite length
      *> (1985:XIII.3.8.4 GR3). D1's LINE PLUS 1 puts its line on
      *> 0 + 1 = 1 (1985:XIII.3.10.8 GR4d): AAA in columns 1-3 and the
      *> twenty characters B...BZ in columns 990-1009. D2 on line 2:
      *> CCC in columns 1000-1002. Why it can fail: a compiler that
      *> bounds a 1985 line by 999 refuses the program (COBOL2710,
      *> COBOL2745), and an engine that cuts the line at 999 loses
      *> the BZ tail and the CCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6024A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb6024a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "AAA".
           05  COLUMN 990 PIC X(20) VALUE "BBBBBBBBBBBBBBBBBBBZ".
       01  D2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1000 PIC X(3) VALUE "CCC".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1.
           CLOSE PRTF.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB6024A.
      *>--- test
      *> id: g85_z01
      *> rules: [1985-GR-XIII.3.11.4-3, 1985-GR-XIII.3.11.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.11.4 GR3 - the RWCS supplies space characters
      *> for all positions of a print line that are not occupied by
      *> printable items: columns 1-2 (before the first item) and
      *> columns 5-7 (between the items) are spaces.
      *> §1985:XIII.3.11.4 GR4 - the leftmost position of the print
      *> line is column number 1, so COLUMN 3 is the third byte of the
      *> line and COLUMN 8 the eighth (with GR2: integer-1 is the
      *> column of the item's leftmost character).
      *> Observing the line: §1985:XIII.3.2.4 GR2 leaves the report
      *> file's logical record structure to the implementor; this
      *> compiler's choice is docs/conformance DOC-A.1-159 (every
      *> edition): one print line is one record, one byte per column,
      *> no prefix. The line is the first of the file (LINE 1 on the
      *> first page), read back one byte per record (DOC-A.1-146 (a)).
      *> Expected: [  AB   CDE], LEAD SPACES, GAP SPACES,
      *> AB AT COLUMN 3, CDE AT COLUMN 8.
      *> GR3 is pinned by the two SPACES lines, GR4 by the two COLUMN
      *> lines; a gap filled with anything but spaces, or columns
      *> counted from 0, prints NOT in its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85Z01R".
           SELECT IN-FILE ASSIGN TO "G85Z01R".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-BYTE             PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LINE             PIC X(10) VALUE SPACES.
       01  WS-I                PIC 99 VALUE 0.
       01  WS-EOF              PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 3  PIC X(2) VALUE "AB".
           05  COLUMN 8  PIC X(3) VALUE "CDE".
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM P-TAKE VARYING WS-I FROM 1 BY 1
               UNTIL WS-I > 10 OR WS-EOF = "Y".
           CLOSE IN-FILE.
           IF WS-EOF = "Y"
               DISPLAY "SHORT FILE".
           DISPLAY "[" WS-LINE "]".
           IF WS-LINE (1:2) = SPACES
               DISPLAY "LEAD SPACES"
           ELSE
               DISPLAY "LEAD NOT SPACES".
           IF WS-LINE (5:3) = SPACES
               DISPLAY "GAP SPACES"
           ELSE
               DISPLAY "GAP NOT SPACES".
           IF WS-LINE (3:2) = "AB"
               DISPLAY "AB AT COLUMN 3"
           ELSE
               DISPLAY "AB NOT AT COLUMN 3".
           IF WS-LINE (8:3) = "CDE"
               DISPLAY "CDE AT COLUMN 8"
           ELSE
               DISPLAY "CDE NOT AT COLUMN 8".
           EXIT PROGRAM.
       P-TAKE.
           READ IN-FILE
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               MOVE IN-BYTE TO WS-LINE (WS-I:1).
       END PROGRAM G85Z01.
      *>--- test
      *> id: 1985-SR-XIII_3_11_3-2
      *> rules: [1985-SR-XIII.3.11.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.11.3 SR2 (THE COLUMN NUMBER CLAUSE). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2745 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 10 PIC X(3) VALUE "AAA".
           05  COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5251_group_indicate_out_of_order_refused_at_85
      *> rules: [1985-SR-XIII.3.11.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5251. §1985:XIII.3.11.3 SR2: "Within a given print
      *> line, the printable items must be defined in ascending column
      *> number order such that each printable item defined occupies a
      *> unique sequence of contiguous character positions." It has no
      *> exception: GROUP INDICATE excuses an item from the order only
      *> from COBOL-2002, where it acts as a PRESENT WHEN clause. COLUMN
      *> 10 is written before COLUMN 1, so the line is refused at 85
      *> (COBOL2745, line 29).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5251B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5251BR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 10 PIC X(3) VALUE "AAA" GROUP INDICATE.
           05  COLUMN 1 PIC X(3) VALUE "BBB" GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5251_group_indicate_overlap_refused_at_85
      *> rules: [1985-SR-XIII.3.11.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5251. §1985:XIII.3.11.3 SR2 requires that "each
      *> printable item defined occupies a unique sequence of
      *> contiguous character positions", with no exception for GROUP
      *> INDICATE (an excuse only from COBOL-2002, where the clause
      *> acts as a PRESENT WHEN clause). Columns 1-5 and 3-5 overlap,
      *> so the line is refused at 85 (COBOL2745, line 27).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5251C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5251CR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AAAAA" GROUP INDICATE.
           05  COLUMN 3 PIC X(3) VALUE "BBB" GROUP INDICATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
