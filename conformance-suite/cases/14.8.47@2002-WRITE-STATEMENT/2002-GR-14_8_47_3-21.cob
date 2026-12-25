*>--- conformance-case
*> id: 2002-GR-14_8_47_3-21
*> rules: [2002-GR-14.8.47.3-21, 2014-GR-14.9.47.3-22, GR-14.9.51.4-25, GR-13.18.34.4-7,
*>    2002-GR-13.16.32.3-7, 2014-GR-13.18.34.3-7]
*> accept: {from: 2002}
*> requires: [A.3-37, A.4.11]
*> source-format: free
*>---
*> §2002:14.8.47.3 GR21: "If the ADVANCING phrase is not used, automatic advancing shall be provided by the implementor
*> to act as if the user has specified AFTER ADVANCING 1 LINE". §2002:14.8.47.3 GR21a: "If integer-1 or the value of the
*> data item referenced by identifier-2 is positive, the representation of the printed page is advanced the number of
*> lines equal to that value". §2002:14.8.47.3 GR21c: "If integer-1 or the value of the data item referenced by
*> identifier-2 is zero, no repositioning of the representation of the printed page is performed". The file has a LINAGE
*> clause, and §2002:13.16.32.3 GR7: "The value in the LINAGE-COUNTER at any given time represents the line number at
*> which the device is positioned within the current page body". It is 1 after the OPEN statement and is displayed after
*> each WRITE statement. ADVANCING PAGE goes to the first line of the next logical page.
*> A compiler that advances no line, or two, for a WRITE statement without the phrase displays another number on the
*> third line and on the fourth. One that advances for zero lines does so on the second. Whether a line is presented
*> before or after the page is advanced is seen only on the medium.
*> The later texts have the same rule: §2014:14.9.47.3 GR22, §2023:14.9.51.4 GR25.
IDENTIFICATION DIVISION.
PROGRAM-ID. ADVLC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRTF ASSIGN TO "ADVLC.TXT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD PRTF LINAGE IS 20 LINES.
01 PR PIC X(5).
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 3.
01 LC PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRTF
    MOVE "LINE" TO PR
    WRITE PR AFTER ADVANCING 2 LINES
    MOVE LINAGE-COUNTER TO LC DISPLAY "AFTER 2  " LC
    WRITE PR BEFORE ADVANCING 0 LINES
    MOVE LINAGE-COUNTER TO LC DISPLAY "BEFORE 0 " LC
    WRITE PR
    MOVE LINAGE-COUNTER TO LC DISPLAY "DEFAULT  " LC
    WRITE PR BEFORE ADVANCING N LINES
    MOVE LINAGE-COUNTER TO LC DISPLAY "BEFORE N " LC
    WRITE PR AFTER ADVANCING PAGE
    MOVE LINAGE-COUNTER TO LC DISPLAY "PAGE     " LC
    CLOSE PRTF
    STOP RUN.
