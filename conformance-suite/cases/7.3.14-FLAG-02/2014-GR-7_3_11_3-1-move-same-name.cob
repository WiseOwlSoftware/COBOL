*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-move-same-name
*> rules: [GR-7.3.14.4-1, 2014-GR-7.3.11.3-1, 2014-FMT-7.3.11.1,
*>    2014-GR-7.3.11.3-4, 2014-GR-7.3.11.3-2, GR-7.3.14.4-5,
*>    2014-GR-7.3.11.3-5, GR-7.3.14.4-4]
*> accept: {from: 2014}
*> flag: {kind: directive, at: {from: 2014}}
*> control: suite14_flag_02_default_is_off
*> source-format: free
*>---
*> The FLAG-02 warning mechanism "flags the incompatibilities potentially affecting existing programs for the selected option"
*> (§2014:7.3.11.3 GR1, §2023:7.3.14.4 GR1), for MOVE-TO-SAME-NAME: GR4 d) a MOVE of an alphanumeric-edited item to itself is flagged.
*> The warning changes no result.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "AB/CD".
*> The marked line is flagged. The control,
*> suite14_flag_02_default_is_off, is the same program without the
*> directive: its marked line draws no flag. Fails if the compiler
*> reports no diagnostic at the marked line that it does not report for
*> the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AE PIC XX/XX.
PROCEDURE DIVISION.
MAIN-P.
>>FLAG-02 MOVE-TO-SAME-NAME ON
    MOVE "ABCD" TO AE
    DISPLAY AE
    MOVE AE TO AE *> <<
    STOP RUN.
