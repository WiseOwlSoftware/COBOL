*>--- conformance-case
*> id: 2014-GR-7_1-T1_8-flag-02-stage
*> rules: [2014-GR-7.1-T1.8, 2014-DOC-A.1-72, 2014-GR-7.3.11.3-4,
*>    2014-GR-7.1-p2, 2014-GR-7.3.11.3-2]
*> accept: [2014]
*> flag: {kind: directive, at: [2014]}
*> control: 2014-GR-7_1-T1_8-flag-02-stage_control
*> source-format: free
*>---
*> Table 1 row 8 (§2014:7.1) gives FLAG-02 the compilation stage. The statement below exists only after REPLACE, a
*> text manipulation directive, has been processed, so it is flagged only if the directive acts on the text that stage produces.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "ON A B".
*> The marked line is flagged. The control,
*> 2014-GR-7_1-T1_8-flag-02-stage_control, is the same program without
*> the directive: its marked line draws no flag. Fails if the compiler
*> reports no diagnostic at the marked line that it does not report for
*> the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC XBX.
PROCEDURE DIVISION.
    MOVE "AB" TO A.
    REPLACE ==XX1== BY ==MOVE A TO A==.
>>FLAG-02 ALL ON
    DISPLAY "ON " A
    XX1 *> <<
    STOP RUN.
