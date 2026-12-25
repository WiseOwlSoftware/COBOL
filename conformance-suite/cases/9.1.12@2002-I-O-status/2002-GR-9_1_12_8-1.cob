*>--- conformance-case
*> id: 2002-GR-9_1_12_8-1
*> rules: [2002-GR-9.1.12.8-1, 2014-GR-9.1.12.8-1, GR-9.1.13.9-1,
*>    2014-GR-14.9.26.3-25, 2002-GR-14.8.26.3-25, 2014-GR-14.9.26.3-21,
*>    2002-GR-14.8.26.3-21, GR-14.9.27.4-4, GR-14.9.27.4-22,
*>    2002-GR-9.1.14-2, 2014-GR-9.1.14-2, GR-9.1.15-2,
*>    2002-GR-9.1.14-3, GR-9.1.15-3]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-34, A.4.7]
*> source-format: free
*>---
*> §2002:9.1.12.8 GR1: "A file sharing conflict condition exists because an OPEN statement is attempted on a physical
*> file and that physical file is already open by another file connector in a manner that conflicts with this request."
*> The program has one line or more for each of the five violations a) to e), named by the first letter of the line,
*> with two file connectors of one run unit. STILL DATA shows that the refused OPEN OUTPUT did not empty the file, and
*> FREE 00 that an OPEN with NO OTHER succeeds when no other connector is open. A compiler that lets one of the opens
*> through, or gives another status, prints another line.
*> The later texts have the same rule: §2014:9.1.12.8 GR1, §2023:9.1.13.9 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHR61.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "SHR61"
        ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS SA.
    SELECT FB ASSIGN TO "SHR61"
        ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL
        FILE STATUS IS SB.
DATA DIVISION.
FILE SECTION.
FD  FA.
01  RA PIC X(4).
FD  FB.
01  RB PIC X(4).
WORKING-STORAGE SECTION.
01  SA PIC XX VALUE "??".
01  SB PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT SHARING WITH ALL OTHER FA
    MOVE "DATA" TO RA
    WRITE RA
    CLOSE FA
    OPEN INPUT SHARING WITH NO OTHER FA
    DISPLAY "HOLD NO OTHER " SA
    OPEN INPUT SHARING WITH ALL OTHER FB
    DISPLAY "A INPUT " SB
    CLOSE FA
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "HOLD ALL OTHER " SA
    OPEN INPUT SHARING WITH NO OTHER FB
    DISPLAY "B NO OTHER " SB
    CLOSE FA
    OPEN INPUT SHARING WITH READ ONLY FA
    DISPLAY "HOLD READ ONLY " SA
    OPEN I-O SHARING WITH ALL OTHER FB
    DISPLAY "C I-O " SB
    OPEN EXTEND SHARING WITH ALL OTHER FB
    DISPLAY "C EXTEND " SB
    CLOSE FA
    OPEN I-O SHARING WITH ALL OTHER FA
    DISPLAY "HOLD I-O " SA
    OPEN INPUT SHARING WITH READ ONLY FB
    DISPLAY "D HELD I-O " SB
    CLOSE FA
    OPEN EXTEND SHARING WITH ALL OTHER FA
    DISPLAY "HOLD EXTEND " SA
    OPEN INPUT SHARING WITH READ ONLY FB
    DISPLAY "D HELD EXTEND " SB
    CLOSE FA
    OPEN INPUT SHARING WITH ALL OTHER FA
    DISPLAY "HOLD INPUT " SA
    OPEN OUTPUT SHARING WITH ALL OTHER FB
    DISPLAY "E OUTPUT " SB
    READ FA AT END MOVE "GONE" TO RA END-READ
    DISPLAY "STILL " RA
    CLOSE FA
    OPEN INPUT SHARING WITH NO OTHER FB
    DISPLAY "FREE " SB
    CLOSE FB
    STOP RUN.
