*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-range-index
*> rules: [GR-7.3.14.4-1, 2014-GR-7.3.11.3-1, 2014-FMT-7.3.11.1,
*>    2014-GR-7.3.11.3-4, GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
*> accept: {from: 2014}
*> flag: {kind: directive, at: {from: 2014}}
*> control: 2014-GR-7_3_11_3-1-range-index_control
*> source-format: free
*>---
*> The FLAG-02 warning mechanism "flags the incompatibilities potentially affecting existing programs for the selected option"
*> (§2014:7.3.11.3 GR1, §2023:7.3.14.4 GR1), for RANGE-EXCEPTION-FOR-INDEX: GR4 e) a SET that assigns an index while EC-RANGE-INDEX checking is on is flagged.
*> The warning changes no result.
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: "B".
*> The marked line is flagged. The control,
*> 2014-GR-7_3_11_3-1-range-index_control, is the same program without
*> the directive: its marked line draws no flag. Fails if the compiler
*> reports no diagnostic at the marked line that it does not report for
*> the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 EL PIC X OCCURS 3 INDEXED BY IX.
PROCEDURE DIVISION.
MAIN-P.
>>FLAG-02 RANGE-EXCEPTION-FOR-INDEX ON
>>TURN EC-RANGE-INDEX CHECKING ON
    MOVE "ABC" TO TB
    SET IX TO 2 *> <<
    DISPLAY EL(IX)
    STOP RUN.
