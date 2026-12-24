*>--- conformance-case
*> id: 2014-GR-7_3_11_3-1-range-index_control
*> rules: [GR-7.3.14.4-5, 2014-GR-7.3.11.3-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:7.3.14.4 GR5: "If the FLAG-02 directive is not specified, the
*> default for all options is off." The control of
*> 2014-GR-7_3_11_3-1-range-index: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLGOPT3C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 EL PIC X OCCURS 3 INDEXED BY IX.
PROCEDURE DIVISION.
MAIN-P.
>>TURN EC-RANGE-INDEX CHECKING ON
    MOVE "ABC" TO TB
    SET IX TO 2 *> <<
    DISPLAY EL(IX)
    STOP RUN.
