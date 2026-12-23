*>--- conformance-case
*> id: receive-without-giving
*> rules: [FMT-14.9.31.2]
*> source-format: free
*>---
*> §2023:14.9.31.2 prints GIVING underlined and outside every bracket, so it is a keyword "required in order to select the
*> functionality associated with that keyword" (§2023:5.2.2): the statement below, which goes from data-name-1 to identifier-1
*> without it, is not the general format.
IDENTIFICATION DIVISION.
PROGRAM-ID. RCVNOGIV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-TAG USAGE MESSAGE-TAG.
01 WS-MSG PIC X(8).
01 WS-LEN PIC 9(8).
PROCEDURE DIVISION.
MAIN-P.
    RECEIVE WS-TAG WS-MSG WS-LEN.
    STOP RUN.
