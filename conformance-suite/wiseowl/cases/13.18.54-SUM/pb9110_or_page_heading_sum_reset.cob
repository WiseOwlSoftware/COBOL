*>--- conformance-case
*> id: pb9110_or_page_heading_sum_reset
*> rules: [GR-13.18.54.4-2, GR-13.18.54.4-7, GR-13.18.57.4-6,
*>    2014-GR-13.18.54.3-2, 2014-GR-13.18.54.3-7, 2014-GR-13.18.57.3-6,
*>    2002-GR-13.16.52.3-2, 2002-GR-13.16.52.3-7, 2002-GR-13.16.55.3-6]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> kb/Work PB9110 - the sum counter of a control heading that a page advance
*> prints again. ISO §2023:13.18.54.4 GR2: "the sum counter is reset to zero and
*> the size error indicator is unset at the end of the processing of the report
*> group in which it is printed or, if the RESET phrase is specified, at the end
*> of the processing of the control footing for the specified level of control".
*> GR7 a): "adding takes place when the report group description containing
*> data-name-1 is processed". §2023:13.18.57.4 GR6 c) has the heading "printed in
*> addition after each page advance"; a heading so printed is processed like any
*> other (docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md).
*> DERIVATION. PAGE LIMIT 5, FIRST DETAIL 2: the page heading on 1, the control
*> heading on 2, details on 3, 4 and 5. S and T, in the control heading, sum V at
*> every GENERATE (GR7 c); T has RESET ON FINAL; the report footing's U sums S
*> when the heading is processed (SR4 f, GR7 a). The heading's USE BEFORE
*> REPORTING procedure shows S as the heading prints it. A GENERATE that prints a
*> heading has V = 0, so when in the statement V is added does not matter.
*>   V 0: heading, S 0. V 2, V 3: S 5, T 5. The page is full.
*>   V 0: page 2, the heading again with S 5; U becomes 5, S is reset, T is not.
*>   V 4: S 4, T 9.
*>   V 0 and a control break: the heading on line 5, the last, with S 4; U becomes
*>     9, S is reset. The detail then advances to page 3: the heading with S 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9110SR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB9110SR.TXT".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS R.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 1.
01 V PIC 9.
01 SE PIC 9.
01 TE PIC 9.
01 UE PIC 9.
REPORT SECTION.
RD R CONTROLS ARE FINAL K PAGE LIMIT 5 LINES HEADING 1 FIRST DETAIL 2.
01 TYPE PH LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 HEAD TYPE CH K OR PAGE LINE PLUS 1.
   02 S COLUMN 1 PIC 9 SUM V.
   02 T COLUMN 3 PIC 9 SUM V RESET ON FINAL.
01 D TYPE DE LINE PLUS 1 COLUMN 1 PIC X VALUE "D".
01 TYPE RF LINE NEXT PAGE.
   02 U COLUMN 1 PIC 9 SUM S.
PROCEDURE DIVISION.
DECLARATIVES.
H-USE SECTION.
    USE BEFORE REPORTING HEAD.
H-P.
    MOVE S TO SE.
    DISPLAY "heading prints " SE.
END DECLARATIVES.
MAIN SECTION.
P0.
    OPEN OUTPUT PRT.
    INITIATE R.
    MOVE 0 TO V. PERFORM G.
    MOVE 2 TO V. PERFORM G.
    MOVE 3 TO V. PERFORM G.
    MOVE 0 TO V. PERFORM G.
    MOVE 4 TO V. PERFORM G.
    MOVE 0 TO V. MOVE 2 TO K. PERFORM G.
    TERMINATE R.
    CLOSE PRT.
    STOP RUN.
G.
    GENERATE D.
    MOVE S TO SE. MOVE T TO TE. MOVE U TO UE.
    DISPLAY "V " V " S " SE " T " TE " U " UE.
