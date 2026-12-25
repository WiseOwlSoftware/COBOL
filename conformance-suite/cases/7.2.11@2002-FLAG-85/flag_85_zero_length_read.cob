*>--- conformance-case
*> id: flag_85_zero_length_read
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_zero_length_read_control
*> requires: [A.3-43]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 k: "A READ statement that could return a
*> zero-length item or any statement that references a data item that
*> could be a zero-length item shall be flagged." A record of the file
*> may have no character (§2002:8.5.4 rule 4); the one read has three.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85ZR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FL85ZR.DAT".
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 0 TO 5 CHARACTERS DEPENDING ON L.
01 R PIC X(5).
WORKING-STORAGE SECTION.
01 L PIC 9.
01 L-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "ABCDE" TO R
    MOVE 3 TO L
    OPEN OUTPUT F
    WRITE R
    CLOSE F
    MOVE 5 TO L
    OPEN INPUT F
>>FLAG-85 ALL
    READ F AT END DISPLAY "NONE" END-READ *> <<
    MOVE L TO L-E
    DISPLAY "LENGTH" L-E " [" R (1:3) "]"
    CLOSE F
    STOP RUN.
