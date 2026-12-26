*>--- conformance-case
*> id: communication_status_input_output
*> rules: [2002-GR-A.1.2.4-TA.1, 2002-GR-A.1.2.4-p1, 2002-GR-A.1.2.3-34,
*>    2002-FMT-A.1.2.1, 2002-FMT-A.2.3.1, 2002-SR-A.2.5.2-1, 2002-SR-A.2.4.2-1,
*>    2002-SR-A.2.6.2-1, 2002-GR-A.2.4.3-3, 2002-GR-A.2.6.3-4]
*> accept: [2002]
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.1.2.4 Table A.1, §2002:A.1.2.3 GR34: data-name-6 of an input-output
*> CD holds the status of each statement that names the CD. The message control
*> system does not know the terminal: ENABLE, DISABLE and RECEIVE give 21, an
*> unknown source, and SEND and PURGE give 20, an unknown destination. K1 holds
*> XX before each statement. The CD has the INITIAL clause and the series of
*> six data-names.
*> A compiler that gives one status for the unknown name, or leaves the key
*> alone after PURGE or DISABLE, shows another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDSTIO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC X(5) VALUE "HELLO".
COMMUNICATION SECTION.
CD TC FOR INITIAL I-O
    D1 T1 TM L1 E1 K1.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "SUITE-NONE-T" TO TM
    MOVE 5 TO L1
    MOVE "XX" TO K1
    ENABLE I-O TERMINAL TC
    DISPLAY "ENABLE " K1
    MOVE "XX" TO K1
    DISABLE I-O TERMINAL TC
    DISPLAY "DISABLE " K1
    MOVE "XX" TO K1
    SEND TC FROM M WITH EMI
    DISPLAY "SEND " K1
    MOVE "XX" TO K1
    PURGE TC
    DISPLAY "PURGE " K1
    MOVE "XX" TO K1
    RECEIVE TC MESSAGE INTO M NO DATA CONTINUE END-RECEIVE
    DISPLAY "RECEIVE " K1
    STOP RUN.
