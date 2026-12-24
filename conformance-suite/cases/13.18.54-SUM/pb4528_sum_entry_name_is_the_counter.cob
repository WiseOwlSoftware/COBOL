*>--- conformance-case
*> id: pb4528_sum_entry_name_is_the_counter
*> rules: [GR-13.18.54.4-5, 2014-GR-13.18.54.3-5]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4528, PB4613. Fails on the fault that record is of: Report Writer: the data-name of a SUM entry refers to the
*> printed field, not to the sum counter.
*> §2023:13.18.54.4 rule 5 (2014, 2023): "If a data-name immediately follows the level number in the entry containing the SUM
*> clause, the data-name is the name of the sum counter, not the name of the associated printable item, if any." Rule 1: "The
*> sum counter is a conceptual data item that behaves as a data item of the category numeric" and "The sum counter is signed,
*> whether or not the corresponding PICTURE clause has an operational sign." Rule 7 c) 1.: the addend is added "whenever any
*> GENERATE statement is executed for the current report". Rule 12: "It is permissible for procedure division statements to
*> alter the content of sum counters." So RP-TOT is 100 after the first GENERATE, 150 after the second, 151 after the ADD,
*> and the footing prints 000151. Expected (the sign's representation in DISPLAY is the implementor's):
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4528FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-REPORT ASSIGN TO "sumctr.out".
DATA DIVISION.
FILE SECTION.
FD F-REPORT REPORT IS R-SALES.
WORKING-STORAGE SECTION.
01 WS-AMT PIC 9(4) VALUE 0.
REPORT SECTION.
RD R-SALES CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
01 RP-DET TYPE DETAIL LINE PLUS 1.
   02 COLUMN 1 PIC 9(4) SOURCE WS-AMT.
01 TYPE CONTROL FOOTING FINAL LINE PLUS 2.
   02 RP-TOT COLUMN 1 PIC 9(6) SUM OF WS-AMT.
PROCEDURE DIVISION.
    OPEN OUTPUT F-REPORT
    INITIATE R-SALES
    MOVE 100 TO WS-AMT
    GENERATE RP-DET
    DISPLAY "A " RP-TOT
    MOVE 50 TO WS-AMT
    GENERATE RP-DET
    DISPLAY "B " RP-TOT
    ADD 1 TO RP-TOT
    DISPLAY "C " RP-TOT
    TERMINATE R-SALES
    CLOSE F-REPORT
    STOP RUN.
