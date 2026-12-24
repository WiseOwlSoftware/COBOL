*>--- conformance-case
*> id: 2014-GR-7_1-T1_8-flag-02-stage_control
*> rules: [2014-GR-7.3.11.3-5]
*> accept: [2014]
*> source-format: free
*>---
*> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not specified, the
*> default for all options is off." The control of
*> 2014-GR-7_1-T1_8-flag-02-stage: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGSTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC XBX.
PROCEDURE DIVISION.
    MOVE "AB" TO A.
    REPLACE ==XX1== BY ==MOVE A TO A==.
    DISPLAY "ON " A
    XX1 *> <<
    STOP RUN.
