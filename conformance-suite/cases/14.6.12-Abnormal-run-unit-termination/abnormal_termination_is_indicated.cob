*>--- conformance-case
*> id: abnormal_termination_is_indicated
*> rules: [2002-GR-14.5.11-p2, 2014-GR-14.6.11-p2, GR-14.6.12-p5]
*> accept: {from: 2002}
*> requires: [A.3-44, A.3-46]
*> termination: error
*> source-format: free
*>---
*> §2023:14.6.12 p5: "The operating system shall indicate an abnormal termination of the run unit if such a capability
*> exists within the operating system" (§2014:14.6.11 p2 and §2002:14.5.11 p2 likewise).
*> The capability is A.3-44 (§2002:B.3 item 31, §2014:A.3 item 38, §2023:A.3 item 44: "The capability of indicating
*> abnormal termination of the run unit is dependent on the capabilities of the processor"), and the adapter says which
*> exit statuses indicate which termination.
*> The subscript 4 of a table of three raises EC-BOUND-SUBSCRIPT, a fatal exception condition for which checking is on;
*> no exception processing procedure applies, so the run unit ends abnormally there. Fails if a run unit that ends
*> abnormally indicates a normal termination, or if the condition does not end it.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ABNINDP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TBL.
   05 ELEM PIC X OCCURS 3 TIMES VALUE "A".
01 N PIC 9 VALUE 4.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "BEFORE THE END"
    MOVE "B" TO ELEM (N)
    DISPLAY "AFTER THE END"
    STOP RUN.
