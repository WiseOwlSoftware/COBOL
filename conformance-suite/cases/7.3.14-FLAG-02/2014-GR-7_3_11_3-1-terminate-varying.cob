*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-terminate-varying
*> rules: [GR-7.3.14.4-1, 2014-GR-7.3.11.3-1, 2014-FMT-7.3.11.1,
*>    2014-GR-7.3.11.3-4, GR-7.3.14.4-5, 2014-GR-7.3.11.3-5, GR-7.3.14.4-4]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> flag: {kind: directive, at: {from: 2014}}
*> control: 2014-GR-7_3_11_3-1-terminate-varying_control
*> source-format: free
*>---
*> The FLAG-02 warning mechanism "flags the incompatibilities potentially affecting existing programs for the selected option"
*> (§2014:7.3.11.3 GR1, §2023:7.3.14.4 GR1), for TERMINATE-WITH-VARYING: GR4 f) a TERMINATE of a report whose description has a VARYING clause is flagged.
*> The warning changes no result.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "5".
*> The marked line is flagged. The control,
*> 2014-GR-7_3_11_3-1-terminate-varying_control, is the same program
*> without the directive: its marked line draws no flag. Fails if the
*> compiler reports no diagnostic at the marked line that it does not
*> report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "flgoptf.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 R PIC X VALUE "5".
REPORT SECTION.
RD R1.
01 D1 TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMN 1 PIC X VALUE "A" OCCURS 2 STEP 2 VARYING V1 FROM 1.
PROCEDURE DIVISION.
MAIN-P.
>>FLAG-02 TERMINATE-WITH-VARYING ON
    OPEN OUTPUT RPTF
    INITIATE R1
    GENERATE D1
    TERMINATE R1 *> <<
    CLOSE RPTF
    DISPLAY R
    STOP RUN.
