*>--- conformance-case
*> id: communication_status_input
*> rules: [2002-GR-A.1.2.4-TA.1, 2002-GR-A.1.2.4-p1, 2002-FMT-A.2.3.1,
*>    2002-FMT-A.2.5.1, 2002-FMT-A.1.2.1, 2002-GR-A.2.5.3-5]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.1.2.4 Table A.1: the status key of an input CD whose queue and
*> source the message control system does not know. ACCEPT MESSAGE COUNT,
*> ENABLE INPUT, DISABLE INPUT and RECEIVE give 20, an unknown queue; ENABLE
*> and DISABLE INPUT TERMINAL give 21, an unknown source. K1 holds XX before
*> each statement. The CD has the INITIAL clause and the series of eleven
*> data-names.
*> A compiler that takes the TERMINAL phrase to name the queue shows 20 for it.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDSTIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC X(5) VALUE "HELLO".
COMMUNICATION SECTION.
CD IC FOR INITIAL INPUT
    Q1 S1 S2 S3 D1 T1 SR L1 E1 K1 C1.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "SUITE-NONE-Q" TO Q1
    MOVE SPACES TO S1 S2 S3
    MOVE "SUITE-NONE-T" TO SR
    MOVE "XX" TO K1
    ACCEPT IC MESSAGE COUNT
    DISPLAY "ACCEPT " K1
    MOVE "XX" TO K1
    ENABLE INPUT IC
    DISPLAY "ENABLE INPUT " K1
    MOVE "XX" TO K1
    DISABLE INPUT IC
    DISPLAY "DISABLE INPUT " K1
    MOVE "XX" TO K1
    ENABLE INPUT TERMINAL IC
    DISPLAY "ENABLE INPUT TERMINAL " K1
    MOVE "XX" TO K1
    DISABLE INPUT TERMINAL IC
    DISPLAY "DISABLE INPUT TERMINAL " K1
    MOVE "XX" TO K1
    RECEIVE IC MESSAGE INTO M NO DATA CONTINUE END-RECEIVE
    DISPLAY "RECEIVE MESSAGE " K1
    MOVE "XX" TO K1
    RECEIVE IC SEGMENT INTO M NO DATA CONTINUE END-RECEIVE
    DISPLAY "RECEIVE SEGMENT " K1
    STOP RUN.
