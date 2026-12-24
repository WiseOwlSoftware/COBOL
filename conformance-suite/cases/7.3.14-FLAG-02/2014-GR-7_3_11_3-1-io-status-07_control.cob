*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-io-status-07_control
*> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
*> accept: {from: 2014}
*> requires: [A.3-30]
*> source-format: free
*>---
*> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not specified, the
*> default for all options is off." The control of
*> 2014-GR-7_3_11_3-1-io-status-07: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT2C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "flgoptc.dat".
DATA DIVISION.
FILE SECTION.
FD SF.
01 SF-REC PIC X(5).
WORKING-STORAGE SECTION.
01 R PIC X VALUE "5".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT SF
    CLOSE SF WITH NO REWIND *> <<
    DISPLAY R
    STOP RUN.
