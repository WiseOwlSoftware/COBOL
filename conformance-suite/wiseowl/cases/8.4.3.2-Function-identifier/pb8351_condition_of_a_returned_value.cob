*>--- conformance-case
*> id: pb8351_condition_of_a_returned_value
*> rules: [GR-8.4.3.2.4-6, RV-15.19.4-2, DOC-A.1-31]
*> accept: {from: 2023}
*> source-format: free
*>---
*> kb/Work PB8351, determination D-FUNCTION-NOT-ACTIVATED. CONVERT raises
*> EC-DATA-CONVERSION for a character of its value that has no one-byte image
*> and uses the byte "?" (X"3F", DOC-A.1-31). That is after its argument was
*> evaluated: the function was activated and its value stands, and with no
*> procedure for the nonfatal condition the statement goes on (2023:14.6.13.1.4).
*> As the argument of another function the same condition exists before that
*> function is activated, so it is not (2023:8.4.3.2.4 GR6a), nor is CONVERT
*> when its own argument meets one: H keeps its content.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8351C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X.
01 V REDEFINES G.
   05 B BINARY-CHAR UNSIGNED.
01 H PIC XX.
PROCEDURE DIVISION.
MP.
    MOVE "€" TO GA
    >>TURN EC-DATA-CONVERSION CHECKING ON
    MOVE "--" TO H
    MOVE FUNCTION CONVERT(GA ANUM ANUM HEX) TO H
    DISPLAY "ALONE        " H
    MOVE "--" TO H
    MOVE FUNCTION REVERSE(FUNCTION CONVERT(GA ANUM ANUM HEX)) TO H
    DISPLAY "AN ARGUMENT  " H
    MOVE "--" TO H
    MOVE FUNCTION CONVERT(FUNCTION CHAR(B) ANUM ANUM HEX) TO H
    DISPLAY "ITS ARGUMENT " H
    MOVE "A" TO GA
    MOVE FUNCTION REVERSE(FUNCTION CONVERT(GA ANUM ANUM HEX)) TO H
    DISPLAY "NO CONDITION " H
    STOP RUN.
END PROGRAM PB8351C.
