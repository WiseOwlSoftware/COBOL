*>--- conformance-case
*> id: generate_page_advance_evaluates_code
*> rules: [2002-GR-14.8.15.3-6, 2014-GR-14.9.15.3-6, GR-14.9.16.4-6,
*>    2002-GR-14.8.15.3-5]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.9.16.4 GR6 (§2014:14.9.15.3 GR6, §2002:14.8.15.3 GR6): a page fit test that is unsuccessful "results
*> in a page advance, consisting of the following actions in this order: a) If a page footing is defined it is
*> printed. b) An advance is made to the next physical page. c) If the associated report description entry
*> contains a CODE clause with an identifier operand, the identifier is evaluated." After it PAGE-COUNTER is
*> incremented, LINE-COUNTER is set to zero, and "f) If a page heading is defined it is printed."
*> The identifier of the CODE clause is a function that displays a line; the USE procedures of the page footing
*> and the page heading display PAGE-COUNTER and LINE-COUNTER. The details stand on the lines 2 and 3, and LAST
*> DETAIL is 3, so the third GENERATE advances the page: the footing on page 1, the function, the heading on page
*> 2 with LINE-COUNTER zero. The function is silent until the first page is begun, because the rule fixes its
*> place in a page advance.
*> A compiler that evaluates the identifier before the page footing, after the page heading or not at all
*> displays another order.
IDENTIFICATION DIVISION.
FUNCTION-ID. GPACODE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GPASHOW PIC X EXTERNAL.
LINKAGE SECTION.
01 R PIC XX.
PROCEDURE DIVISION RETURNING R.
    IF GPASHOW = "Y"
        DISPLAY "CODE EVALUATED"
    END-IF
    MOVE "Q1" TO R
    GOBACK.
END FUNCTION GPACODE.
IDENTIFICATION DIVISION.
PROGRAM-ID. GPAMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION GPACODE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "gpamain.txt".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R.
WORKING-STORAGE SECTION.
01 GPASHOW PIC X EXTERNAL.
01 PC PIC Z9.
01 LC PIC Z9.
REPORT SECTION.
RD R CODE IS FUNCTION GPACODE
   PAGE LIMIT 6 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 3 FOOTING 4.
01 PH1 TYPE PAGE HEADING LINE 1 COLUMN 1 PIC XX VALUE "PH".
01 D1 TYPE DETAIL LINE PLUS 1 COLUMN 1 PIC XX VALUE "DE".
01 PF1 TYPE PAGE FOOTING LINE 6 COLUMN 1 PIC XX VALUE "PF".
PROCEDURE DIVISION.
DECLARATIVES.
A SECTION.
    USE BEFORE REPORTING PH1.
A1.
    MOVE PAGE-COUNTER TO PC
    MOVE LINE-COUNTER TO LC
    DISPLAY "PAGE HEADING, PAGE" PC " LINE" LC.
B SECTION.
    USE BEFORE REPORTING PF1.
B1.
    IF GPASHOW = "Y"
        MOVE PAGE-COUNTER TO PC
        MOVE LINE-COUNTER TO LC
        DISPLAY "PAGE FOOTING, PAGE" PC " LINE" LC
    END-IF.
END DECLARATIVES.
M SECTION.
M1.
    MOVE "N" TO GPASHOW
    OPEN OUTPUT F
    INITIATE R
    DISPLAY "GENERATE 1"
    GENERATE D1
    DISPLAY "GENERATE 2"
    GENERATE D1
    MOVE "Y" TO GPASHOW
    DISPLAY "GENERATE 3"
    GENERATE D1
    MOVE "N" TO GPASHOW
    TERMINATE R
    CLOSE F
    STOP RUN.
END PROGRAM GPAMAIN.
