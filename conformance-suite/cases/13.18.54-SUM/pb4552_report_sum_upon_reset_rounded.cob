*>--- conformance-case
*> id: pb4552_report_sum_upon_reset_rounded
*> rules: [FMT-13.18.54.2, SR-13.18.54.3-1, SR-13.18.54.3-3, SR-13.18.54.3-8, GR-13.18.54.4-7, GR-13.18.54.4-2,
*>    2014-SR-13.18.54.2-1, 2014-SR-13.18.54.2-3, 2014-SR-13.18.54.2-8, 2014-GR-13.18.54.3-7, 2014-GR-13.18.54.3-2,
*>    2014-FMT-13.18.54.1, 2002-FMT-13.16.52.1, 2002-SR-13.16.52.2-1,
*>    2002-GR-13.16.52.3-7]
*> accept: {from: 2002}
*> output-file: {name: pb4552.txt, expected: pb4552_report_sum_upon_reset_rounded_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*>---
*> kb/Work PB4552, PB4613. Fails on the fault that record is of: report SUM clause: UPON with RESET, UPON with two details, a
*> repeated SUM keyword and ROUNDED are refused.
*> The program is legal. The report file holds the detail line `12` twice, then the control footing for WS-K with `024` (12 +
*> 12; this sum counter is reset only at FINAL), then the final control footing `048 034 024` in columns 5, 9 and 13: 48 for
*> the first item, because a detail named twice in UPON is added twice per GENERATE; (12 + 5) * 2 = 34 for the second; 24 for
*> the third (ROUNDED changes nothing for integers). The SUM clause with UPON, RESET and a repeated SUM keyword is in COBOL
*> 1985, and its ROUNDED phrase is in COBOL 2002: §2014:13.18.54.1 and §2002:13.16.52.1 have the format of 2023.
*> §2023:13.18.54.2: "[ UPON { data-name-2 } … ]"
*> §2023:13.18.54.2: "RESET ON"
*> §2023:13.18.54.3: "The whole clause is referred to as a SUM clause even though the SUM keyword may appear more than once"
*> §2023:13.18.54.3: "The ROUNDED phrase may be specified in the SUM clause only if the COLUMN clause is specified for the
*> subject of the entry"
*> §2023:13.18.54.3: "If the current report group is a control footing, its level of control shall be a lower level than that
*> of data-name-3"
*> §2023:13.18.54.4: "It is permissible for the UPON phrase to contain two or more instances of data-name-2 that specify the
*> same detail"
*> §2023:13.18.54.4: "If an UPON phrase is specified, whenever any GENERATE statement is executed for a detail referenced by
*> the UPON phrase"
*> §2023:13.18.54.4: "if the RESET phrase is specified, at the end of the processing of the control footing for the specified
*> level of control"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4552FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT RPT-FILE ASSIGN TO "pb4552.txt".
DATA DIVISION.
FILE SECTION.
FD RPT-FILE REPORT IS RPT-A.
WORKING-STORAGE SECTION.
01 WS-A PIC 99 VALUE 12.
01 WS-B PIC 99 VALUE 5.
01 WS-K PIC X VALUE "K".
REPORT SECTION.
RD RPT-A
CONTROLS ARE FINAL WS-K
PAGE LIMIT IS 20 LINES.
01 RPT-DET TYPE IS DETAIL LINE PLUS 1.
05 COLUMN 1 PIC 99 SOURCE IS WS-A.
01 TYPE CONTROL FOOTING WS-K LINE PLUS 1.
05 COLUMN 1 PIC 999 SUM OF WS-A UPON RPT-DET RESET ON FINAL.
01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
05 COLUMN 5 PIC 999 SUM OF WS-A UPON RPT-DET RPT-DET.
05 COLUMN 9 PIC 999 SUM OF WS-A SUM OF WS-B.
05 COLUMN 13 PIC 999 SUM OF WS-A ROUNDED.
PROCEDURE DIVISION.
OPEN OUTPUT RPT-FILE
INITIATE RPT-A
GENERATE RPT-DET
GENERATE RPT-DET
TERMINATE RPT-A
CLOSE RPT-FILE
STOP RUN.
