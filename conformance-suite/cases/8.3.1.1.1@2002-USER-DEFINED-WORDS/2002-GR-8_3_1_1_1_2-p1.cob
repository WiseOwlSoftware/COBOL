*>--- conformance-case
*> id: 2002-GR-8_3_1_1_1_2-p1
*> rules: [2002-GR-8.3.1.1.1.2-p1]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.3.1.1.1.2 p1: "A cd-name identifies an MCS interface area described in a communication description entry
*> within the communication section of the data division." Two communication description entries for input have items of
*> the same names. The cd-name tells the two areas apart: the values moved to the items of CD-A and to those of CD-B are
*> both there afterwards. No message control system is asked.
*> A compiler that has one area for both displays the values of CD-B twice. One that does not take a cd-name as a
*> qualifier refuses the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDNAMEQ.
DATA DIVISION.
COMMUNICATION SECTION.
CD CD-A FOR INPUT SYMBOLIC QUEUE IS Q STATUS KEY IS S.
CD CD-B FOR INPUT SYMBOLIC QUEUE IS Q STATUS KEY IS S.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "QUEUE-A" TO Q OF CD-A
    MOVE "QUEUE-B" TO Q OF CD-B
    MOVE "AA" TO S OF CD-A
    MOVE "BB" TO S OF CD-B
    DISPLAY "CD-A " Q OF CD-A " " S OF CD-A
    DISPLAY "CD-B " Q OF CD-B " " S OF CD-B
    STOP RUN.
