*>--- conformance-case
*> id: pb9018_code_identifier_with_headings
*> rules: [2002-GR-13.16.12.3-3, 2014-GR-13.18.12.3-3, GR-13.18.12.4-3,
*>    FMT-13.18.16.2, 2014-FMT-13.18.16.1, 2002-FMT-13.16.15.1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> kb/Work PB9018. §2002:13.16.12.3 GR3 (§2014:13.18.12.3 GR3, §2023:13.18.12.4 GR3): "If identifier-1 is specified, it is
*> evaluated at the start of the processing for each body group, either during page advance processing, as detailed in the
*> GENERATE statement, or whenever page advance processing is not performed." The first GENERATE presents a report heading,
*> which is not a body group, and two body groups, the control heading and the detail: two evaluations. The second presents
*> one detail, on the same page: one evaluation. A compiler that evaluates the identifier again for the group that follows
*> the opening headings displays one line more.
IDENTIFICATION DIVISION.
FUNCTION-ID. CODEF.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC XX.
PROCEDURE DIVISION RETURNING R.
    DISPLAY "CODE EVALUATED"
    MOVE "Q1" TO R
    GOBACK.
END FUNCTION CODEF.
IDENTIFICATION DIVISION.
PROGRAM-ID. CODEEV.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION CODEF.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPT-FILE ASSIGN TO "CODEEV.TXT".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT.
REPORT SECTION.
RD RPT CODE IS FUNCTION CODEF
   PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 10 FOOTING 15
   CONTROL IS FINAL.
01 TYPE REPORT HEADING LINE 1 COLUMN 1 PIC X(2) VALUE "RH".
01 TYPE CONTROL HEADING FINAL LINE PLUS 1 COLUMN 1 PIC X(2) VALUE "CH".
01 DET TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X(3) VALUE "ONE".
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X(3) VALUE "TWO".
PROCEDURE DIVISION.
    OPEN OUTPUT RPT-FILE
    DISPLAY "INITIATE"
    INITIATE RPT
    DISPLAY "GENERATE 1"
    GENERATE DET
    DISPLAY "GENERATE 2"
    GENERATE DET
    DISPLAY "TERMINATE"
    TERMINATE RPT
    CLOSE RPT-FILE
    STOP RUN.
END PROGRAM CODEEV.
