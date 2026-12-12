*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1222-column-past-page-width
*> rules: [SR-13.18.14.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR8 b): "The rightmost column positions of all absolute items shall not exceed the page
      *> width."   cite.py: OK  13.18.14.3 8) b)  (Syntax rules)
      *> The page width is 12 and the item at COLUMN 10 is five wide, so its rightmost column is 14. (SR6, COBOL2710, bounds the
      *> OPERAND, 10; SR8 b) bounds the item's end.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222COLUMNPASTPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222COLUMNPASTPAGE.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 10 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-relative-tail-largest-past-page-width
*> rules: [SR-13.18.14.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR8 c): relative items at the end of a line "shall not cause the page width to be
      *> exceeded unless each of them is subject to a different PRESENT WHEN clause, in which case this rule applies only to the
      *> largest of them."   cite.py: OK  13.18.14.3 8) c)  (Syntax rules)
      *> The two items carry different clauses, so only the largest is judged: COLUMN PLUS 3 over twelve columns, alone, starts at
      *> column 3 and ends at 14, past the page width 12.
      *> (PRESENT WHEN is a COBOL 2002 clause, so the program is refused for this rule at 2002 and later.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222RELATIVETAILLA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222RELATIVETAILLA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(6) VALUE "ABCDEF"
               PRESENT WHEN WS-ON = 1.
           03  COLUMN PLUS 3 PIC X(12) VALUE "VWXYZVWXYZVW"
               PRESENT WHEN WS-ON = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-relative-tail-past-page-width
*> rules: [SR-13.18.14.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.14.3 SR8 c): "If the report line ends in a set of relative printable items or consists only
      *> of such, they shall not cause the page width to be exceeded unless each of them is subject to a different PRESENT WHEN
      *> clause".   cite.py: OK  13.18.14.3 8) c)  (Syntax rules)
      *> 13.18.14.4 GR8: the leftmost column of a relative item is the horizontal counter plus integer-2.
      *> cite.py: OK  13.18.14.4 8)  (General rules)
      *> The first item ends in column 6, so COLUMN PLUS 3 starts at column 9 and its five columns end at 13, past the page width
      *> 12, and the item is subject to no PRESENT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222RELATIVETAILPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222RELATIVETAILPA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(6) VALUE "ABCDEF".
           03  COLUMN PLUS 3 PIC X(5) VALUE "VWXYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1188_report_nonfatal_raise
*> rules: [SR-13.18.14.3-8, GR-13.18.14.4-4, GR-13.18.14.4-5, GR-13.18.35.4-2, GR-13.18.41.4-3, GR-14.9.46.4-5]
*> accept: [2002]
*> portable: unverified
*>---
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
      *> kb/Work PB1188 - the report writer's nonfatal exception
      *> conditions EC-REPORT-COLUMN-OVERLAP, EC-REPORT-PAGE-LIMIT and
      *> EC-REPORT-PAGE-WIDTH are raised where the rules are broken, and
      *> GENERATE / TERMINATE resume where the standard says.
      *>
      *> "If this rule is violated the EC-REPORT-COLUMN-OVERLAP
      *> exception condition is set to exist and the results are
      *> undefined."
      *>   cite.py: OK  §2023:13.18.14.4 GR4  (General rules)
      *> "If this rule is violated the EC-REPORT-PAGE-WIDTH exception
      *> condition is set to exist, the report line is truncated, and
      *> the report line is printed."
      *>   cite.py: OK  §2023:13.18.14.4 GR5  (General rules)
      *> "A report group shall never be split between two pages. If
      *> this rule is violated the EC-REPORT-PAGE-LIMIT exception
      *> condition is set to exist and the results are undefined."
      *>   cite.py: OK  §2023:13.18.35.4 GR2  (General rules)
      *> "If a nonfatal exception condition is raised during the
      *> execution of a GENERATE statement, execution resumes at the
      *> next report item, line, or report group, whichever follows in
      *> logical order."
      *>   cite.py: OK  §2023:14.9.16.4 GR8  (General rules)
      *> "If a nonfatal exception condition is raised during the
      *> execution of a TERMINATE statement, execution resumes at the
      *> next report item, line, or report group, whichever follows in
      *> logical order."
      *>   cite.py: OK  §2023:14.9.46.4 GR5  (General rules)
      *> "If integer-2 is omitted, a value of 999 is assumed for the
      *> page width."
      *>   cite.py: OK  §2023:13.18.39.4 GR5  (General rules)
      *>
      *> The two rules the programs below break at run time are also syntax
      *> rules (§2023:13.18.14.3 SR8 a), b), c); cite.py: OK 13.18.14.3 8)), each
      *> excusing items "subject to a different PRESENT WHEN clause" - and
      *> different clauses may both hold, which is how a legal program
      *> reaches the exception: R-C's overlapping items and R-W's two
      *> relative items carry different clauses and both are present.
      *>
      *> DERIVATION. R-C: "B" at column 3 falls inside "AAA" (columns
      *> 2-4): the declarative runs and GENERATE resumes at the next
      *> item, so the line is " AAA C". R-L (PAGE LIMIT 6, FIRST DETAIL
      *> 2): DE-L is the first body group, so no page fit test; its six
      *> lines go to lines 2..7 and line 7 is past the page limit - the
      *> declarative runs and GENERATE resumes at the next report group,
      *> so L6 is never printed. DE-S then fails its page fit test and
      *> lands on the next page at FIRST DETAIL 2. At TERMINATE the
      *> CONTROL FOOTING FINAL (three lines from LINE-COUNTER 2, trial
      *> 2 + 3 = 5 <= FOOTING 5, so it fits) goes to lines 3..5; the
      *> page footing is absent; the report footing on its own page
      *> prints "RF" at line 1, so TERMINATE got that far. R-T: the
      *> control footing FINAL is eight lines, placed from FIRST DETAIL
      *> 1 after its failed page fit test: line 7 raises, and TERMINATE
      *> resumes at the next group - the report footing, on its own
      *> page. R-W: item W (COLUMN PLUS 1) is column 1; item "12345"
      *> (COLUMN PLUS 995, five wide) alone would be columns 995-999 and fits
      *> the page width 999, but after W the counter is 1 so it starts at 996
      *> and ends at 1000, past 999: the declarative runs and the line is
      *> truncated at 999 and printed (tail "1234 ", length 999).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1188T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRC ASSIGN TO "pb1188c.txt".
           SELECT PRL ASSIGN TO "pb1188l.txt".
           SELECT PRT ASSIGN TO "pb1188t.txt".
           SELECT PRW ASSIGN TO "pb1188w.txt".
           SELECT CHC ASSIGN TO "pb1188c.txt".
           SELECT CHL ASSIGN TO "pb1188l.txt".
           SELECT CHT ASSIGN TO "pb1188t.txt".
           SELECT CHW ASSIGN TO "pb1188w.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRC REPORT IS R-C.
       FD  PRL REPORT IS R-L.
       FD  PRT REPORT IS R-T.
       FD  PRW REPORT IS R-W.
       FD  CHC.
       01  CHC-REC PIC X.
       FD  CHL.
       01  CHL-REC PIC X.
       FD  CHT.
       01  CHT-REC PIC X.
       FD  CHW.
       01  CHW-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-ON   PIC 9     VALUE 1.
       01  WS-TWO  PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-B    PIC X.
       01  WS-I    PIC 9(4)  VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(1000) VALUE SPACES.
       REPORT SECTION.
       RD  R-C.
       01  DE-C TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 2 PIC XXX VALUE "AAA" PRESENT WHEN WS-ON = 1.
               03  COLUMN 3 PIC X VALUE "B" PRESENT WHEN WS-TWO = 1.
               03  COLUMN 6 PIC X VALUE "C".
       RD  R-L CONTROL IS FINAL
           PAGE LIMIT 6 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 5 FOOTING 5.
       01  DE-L TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L2".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L3".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L4".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L5".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "L6".
       01  DE-S TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "S1".
       01  CF-L TYPE CF FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "C1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "C2".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "C3".
       01  RF-L TYPE RF LINE NEXT PAGE.
           03  COLUMN 1 PIC X(2) VALUE "RF".
       RD  R-T CONTROL IS FINAL
           PAGE LIMIT 6 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 6 FOOTING 6.
       01  DE-T TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "D1".
       01  CF-T TYPE CF FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F2".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F3".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F4".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F5".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F6".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F7".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "F8".
       01  RF-T TYPE RF LINE NEXT PAGE.
           03  COLUMN 1 PIC X(2) VALUE "RT".
       RD  R-W.
       01  DE-W TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X VALUE "W" PRESENT WHEN WS-ON = 1.
           03  COLUMN PLUS 995 PIC X(5) VALUE "12345"
               PRESENT WHEN WS-TWO = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-COLUMN-OVERLAP
               EC-REPORT-PAGE-LIMIT EC-REPORT-PAGE-WIDTH.
       NF-P.
           DISPLAY "EC " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRC PRL PRT PRW.
           INITIATE R-C R-L R-T R-W.
           DISPLAY "GENERATE DE-C".
           GENERATE DE-C.
           DISPLAY "GENERATE DE-L".
           GENERATE DE-L.
           DISPLAY "GENERATE DE-S".
           GENERATE DE-S.
           DISPLAY "GENERATE DE-T".
           GENERATE DE-T.
           DISPLAY "GENERATE DE-W".
           GENERATE DE-W.
           DISPLAY "TERMINATE R-L".
           TERMINATE R-L.
           DISPLAY "TERMINATE R-T".
           TERMINATE R-T.
           TERMINATE R-C R-W.
           CLOSE PRC PRL PRT PRW.
           DISPLAY "R-C".
           OPEN INPUT CHC.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHC-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHC.
           PERFORM END-FILE.
           DISPLAY "R-L".
           OPEN INPUT CHL.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHL
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHL-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHL.
           PERFORM END-FILE.
           DISPLAY "R-T".
           OPEN INPUT CHT.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHT
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHT-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHT.
           PERFORM END-FILE.
           DISPLAY "R-W".
           OPEN INPUT CHW.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHW
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHW-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHW.
           PERFORM END-FILE.
           GOBACK.
       TAKE-BYTE.
           IF WS-B = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF WS-B = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               ELSE
                   IF WS-B NOT = X"0D"
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:6) "]"
               IF WS-I > 900
                   DISPLAY "  TAIL [" WS-LINE(996:5) "] LENGTH " WS-I
               END-IF
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END-FILE.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           MOVE 0 TO WS-LN.
           MOVE "N" TO WS-EOF.
END PROGRAM PB1188T.
*>--- test
*> id: pb1059_page_columns_width
*> rules: [SR-13.18.14.3-8, GR-13.18.14.4-5, GR-13.18.39.4-2, GR-13.18.39.4-5, FMT-13.18.39.2]
*> accept: [2002]
*> portable: unverified
*>---
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059W.
      *> kb/Work PB1059 - ISO 13.18.39.2: the PAGE clause's second operand
      *> is the page width,
      *>   PAGE [LIMIT IS | LIMITS ARE] { integer-1 |
      *>        [integer-1 {LINE | LINES}] [integer-2 {COLS | COLUMNS}] } ...
      *>   cite.py: OK  13.18.39.2  (General format)
      *> 13.18.39.4 GR2 b): "Integer-2 is the page width. It defines the
      *> maximum number of print columns that may be accommodated in any
      *> line of the report."
      *>   cite.py: OK  13.18.39.4 2) b)  (General rules)
      *> 13.18.14.4 GR5: "Any report line shall be defined in such a way that,
      *> when printed, the final column position of the last printable item
      *> does not exceed the page width. If this rule is violated the
      *> EC-REPORT-PAGE-WIDTH exception condition is set to exist, the report
      *> line is truncated, and the report line is printed."
      *>   cite.py: OK  13.18.14.4 5)  (General rules)
      *> Before the surface existed the width was the 999 of 13.18.39.4 GR5
      *> whatever the program wrote, and `10 COLUMNS` was a parse error.
      *> 13.18.14.3 SR8 b) bars an ABSOLUTE item from ending past the page
      *> width, and SR8 c) bars relative items at the end of a line from
      *> causing it "unless each of them is subject to a different PRESENT
      *> WHEN clause, in which case this rule applies only to the largest of
      *> them".   cite.py: OK  13.18.14.3 8) c)  (Syntax rules)
      *> So the exception is reached by two relative items under DIFFERENT
      *> PRESENT WHEN clauses, each of which fits alone and which together do
      *> not (the clauses are different; nothing says they exclude each other).
      *> DERIVATION: PAGE LIMIT IS 10 LINES 12 COLUMNS, so the page width is
      *> 12. Item A is COLUMN PLUS 1 and six wide: GR8 starts the counter at
      *> zero, so it occupies columns 1-6. Item B is COLUMN PLUS 3 and five
      *> wide: the counter is 6, so it starts at column 9 and ends at 13, past
      *> 12 (alone it would start at 3 and end at 7). Both conditions hold,
      *> so the exception is set, the line is truncated at column 12 and
      *> printed: columns 9-12 hold "VWXY" and the line is "ABCDEF", two
      *> spaces, then "VWXY". EXCEPTION-STATUS then names EC-REPORT-PAGE-WIDTH.
      *> The read-back numbers each physical line and prints its first 14
      *> bytes.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1059W.TXT".
           SELECT CHK ASSIGN TO "PB1059W.TXT".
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
       RD  R PAGE LIMIT IS 10 LINES 12 COLUMNS.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(6) VALUE "ABCDEF"
               PRESENT WHEN WS-ON = 1.
           03  COLUMN PLUS 3 PIC X(5) VALUE "VWXYZ"
               PRESENT WHEN WS-TWO = 1.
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
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:14) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1059W.
*>--- test
*> id: pb1220-column-alignment-relative
*> rules: [SR-13.18.14.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1220. ISO/IEC 1989:2023 13.18.14.3 SR9: "If LEFT, CENTER, or RIGHT is specified, all the
      *> operands shall be absolute." (cite.py OK). COLUMN RIGHT PLUS 5 writes the alignment word with a
      *> relative operand, which SR9 forbids (COBOL2711).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1220NR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1220-rel.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "A".
             03 COLUMN RIGHT PLUS 5 PIC XXX VALUE "RRR".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
*>--- test
*> id: pb1220_column_alignment
*> rules: [SR-13.18.14.3-9, GR-13.18.14.4-6, GR-13.18.14.4-9, FMT-13.18.14.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> THE COLUMN CLAUSE'S LEFT / CENTER / RIGHT ALIGNMENT PHRASE (kb/Work PB1220). It had no grammar surface:
      *> `COLUMN CENTER 5` was COBOL0309 and `COLUMN RIGHT 10` COBOL0001, so legal source was refused and
      *> GR6 c)/d) and GR9 for an aligned item could not exist. The phrase is a COBOL-2002 form (construct
      *> report-multi-column-2002; the COBOL-85 form was COLUMN NUMBER IS integer-1 alone).
      *>
      *> THE RULES (ISO/IEC 1989:2023 13.18.14, every quotation run through cite.py --check):
      *> 13.18.14.4 GR6 b) LEFT: "integer-1 is the leftmost column of the printable item".
      *> 13.18.14.4 GR6 c) RIGHT: "integer-1 is the rightmost column ... The leftmost column of the printable
      *>   item is integer-1 - printable-size + 1".
      *> 13.18.14.4 GR6 d) 1. CENTER, odd size: "The leftmost column is integer-1 - ((printable-size - 1) / 2);
      *>   the rightmost column is integer-1 + (printable-size / 2), truncated to an integer".
      *> 13.18.14.4 GR6 d) 2. CENTER, even size: "The leftmost column is (integer-1 - (printable-size / 2)) + 1;
      *>   the rightmost column is integer-1 + (printable-size / 2)".
      *> 13.18.14.3 SR9: "If any of the operands is absolute and neither LEFT, CENTER, nor RIGHT is specified,
      *>   LEFT is assumed". 13.18.14.4 GR9: "The rightmost column position of each printable item becomes the
      *>   new value of the horizontal counter", and GR8 puts a relative item at counter + integer-2 - so a
      *>   relative item AFTER an aligned one is placed from the aligned item's RIGHTMOST column.
      *> The alignment phrase stands before IS/ARE and serves every operand of a multiple COLUMN clause.
      *>
      *> DERIVATION (no PAGE clause: 13.18.39.4 GR2 a), so only the printed lines are asserted; all-space lines
      *> are skipped in the readback):
      *>   line 1  RIGHT 10 x3 -> 8-10 RRR | CENTER 15 x3 (odd) -> 14-16 OOO | CENTER 20 x4 (even) -> 19-22
      *>           EEEE | LEFT IS 30 -> 30 L | bare 33 (LEFT assumed) -> 33 D
      *>   line 2  RIGHT 10 -> 8-10 RRR, counter 10; PLUS 2 -> 12 P; CENTER 20 x4 -> 19-22 EEEE, counter 22;
      *>           PLUS 1 -> 23 Q; CENTER 30 x3 -> 29-31 OOO, counter 31; PLUS 3 -> 34 S
      *>   line 3  COLUMNS CENTER ARE 5 15 25, size 3, one VALUE cycling over the three operands (13.18.63.4
      *>           GR23): 4-6, 14-16, 24-26 MMM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1220AL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1220-align.rpt".
           SELECT CHK ASSIGN TO "pb1220-align.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       FD CHK.
       01 CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF  PIC X     VALUE "N".
       01 WS-I    PIC 99    VALUE 0.
       01 WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD R-1.
       01 DET-A TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN RIGHT 10 PIC XXX VALUE "RRR".
             03 COLUMN CENTER 15 PIC XXX VALUE "OOO".
             03 COLUMN CENTER 20 PIC XXXX VALUE "EEEE".
             03 COLUMN LEFT IS 30 PIC X VALUE "L".
             03 COLUMN 33 PIC X VALUE "D".
          02 LINE PLUS 1.
             03 COLUMN RIGHT 10 PIC XXX VALUE "RRR".
             03 COLUMN PLUS 2 PIC X VALUE "P".
             03 COLUMN CENTER 20 PIC XXXX VALUE "EEEE".
             03 COLUMN PLUS 1 PIC X VALUE "Q".
             03 COLUMN CENTER 30 PIC XXX VALUE "OOO".
             03 COLUMN PLUS 3 PIC X VALUE "S".
          02 LINE PLUS 1.
             03 COLUMNS CENTER ARE 5 15 25 PIC XXX VALUE "MMM".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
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
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1220AL.
