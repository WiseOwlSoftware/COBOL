*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-io-status-07
*> rules: [GR-7.3.14.4-1, 2014-GR-7.3.11.3-1, 2014-FMT-7.3.11.1,
*>    2014-GR-7.3.11.3-4, 2014-GR-7.3.11.3-2, GR-7.3.14.4-5,
*>    2014-GR-7.3.11.3-5]
*> accept: {from: 2014}
*> requires: [A.3-30]
*> flag: {kind: directive, at: {from: 2014}}
*> control: 2014-GR-7_3_11_3-1-io-status-07_control
*> source-format: free
*>---
*> The FLAG-02 warning mechanism "flags the incompatibilities potentially affecting existing programs for the selected option"
*> (§2014:7.3.11.3 GR1, §2023:7.3.14.4 GR1), for I-O-STATUS-07: GR4 c) a CLOSE statement that specifies WITH NO REWIND is flagged.
*> The warning changes no result.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "5".
*> The marked line is flagged. The control,
*> 2014-GR-7_3_11_3-1-io-status-07_control, is the same program without
*> the directive: its marked line draws no flag. Fails if the compiler
*> reports no diagnostic at the marked line that it does not report for
*> the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT2.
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
>>FLAG-02 I-O-STATUS-07 ON
    OPEN OUTPUT SF
    CLOSE SF WITH NO REWIND *> <<
    DISPLAY R
    STOP RUN.
