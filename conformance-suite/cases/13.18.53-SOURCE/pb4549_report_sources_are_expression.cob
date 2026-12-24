*>--- conformance-case
*> id: pb4549_report_sources_are_expression
*> rules: [SR-13.18.53.3-1, SR-13.18.53.3-3, GR-13.18.53.4-1, GR-13.18.53.4-2, 2014-SR-13.18.53.2-3,
*>    2014-GR-13.18.53.3-1, 2014-GR-13.18.53.3-2, 2014-SR-13.18.53.2-1]
*> accept: {from: 2014}
*> output-file: {name: pb4549.txt, expected: pb4549_report_sources_are_expression_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4549, PB4613. Fails on the fault that record is of: report SOURCE clause: SOURCES ARE and an
*> arithmetic-expression operand are refused.
*> The program is legal and the report file holds two detail lines `12 017`: column 1 is WS-A, columns 4-6 are the value of
*> WS-A + WS-B.
*> §2023:13.18.53.2: "SOURCES ARE"
*> §2023:13.18.53.3: "SOURCE and SOURCES are synonyms"
*> §2023:13.18.53.3: "If arithmetic-expression-1 or the ROUNDED phrase is specified, the entry shall define either a numeric
*> data item or a numeric-edited data item"
*> §2023:13.18.53.4: "it specifies the sending operand of an implicit MOVE statement in which the data item referenced by
*> identifier-1 is moved to the printable item"
*> §2023:13.18.53.4: "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE statement that is executed
*> implicitly whenever the associated item is printed"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4549FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT RPT-FILE ASSIGN TO "pb4549.txt".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT-A.
WORKING-STORAGE SECTION.
01 WS-A PIC 99 VALUE 12.
01 WS-B PIC 99 VALUE 5.
REPORT SECTION.
RD RPT-A
PAGE LIMIT IS 20 LINES.
01 RPT-DET TYPE IS DETAIL LINE PLUS 1.
05 COLUMN 1 PIC 99 SOURCES ARE WS-A.
05 COLUMN 4 PIC 999 SOURCE IS WS-A + WS-B.
PROCEDURE DIVISION.
OPEN OUTPUT RPT-FILE
INITIATE RPT-A
GENERATE RPT-DET
GENERATE RPT-DET
TERMINATE RPT-A
CLOSE RPT-FILE
STOP RUN.
