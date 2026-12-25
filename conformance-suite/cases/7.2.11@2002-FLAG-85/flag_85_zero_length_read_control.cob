*>--- conformance-case
*> id: flag_85_zero_length_read_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_zero_length_read: the same program with
*> records of one to five characters, and the directive is the same.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85ZRC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FL85ZR.DAT".
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS DEPENDING ON L.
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
