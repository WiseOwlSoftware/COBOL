*>--- conformance-case
*> id: move_unchanged_transfer_sign_and_integer_senders
*> rules: [2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
*> accept: {from: 2014}
*> requires: [A.3-17]
*> source-format: free
*>---
*> §2014:14.9.24.3 GR6, §2023:14.9.25.4 GR6.
*> SAME USAGE, c): the usages of sender and receiver are the same, the data is transferred without change: a
*> signaling NaN stays signaling.
*> SIGN, a): the operational sign of a signed numeric sender is not moved, here one with no character position of
*> its own: 123 and two spaces.
*> LITERAL, d) 3.: an alphanumeric literal is an unsigned integer with a digit for each character: 45.
*> ITEM 40, LITERAL 40, d) 3.: of more than 31 characters the rightmost 31 are used. The receiver has 31 digits,
*> so all of them show: 0 to 9 three times, then 0.
*> UNDERFLOW, d) 4. b.: 1.0E-60 is nearer to zero than FLOAT-BINARY-32 permits, "the numeric value is treated as
*> zero".
IDENTIFICATION DIVISION.
PROGRAM-ID. MOVLEGS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S USAGE FLOAT-BINARY-32.
01 T USAGE FLOAT-BINARY-32 VALUE 1.
01 D USAGE FLOAT-BINARY-64 VALUE 1.0E-60.
01 S3 PIC S9(3) VALUE -123.
01 X5 PIC X(5) VALUE "?????".
01 GN.
   05 N3 PIC 9(3) VALUE 999.
01 X40 PIC X(40) VALUE "1234567890123456789012345678901234567890".
01 GR.
   05 R31 PIC 9(31) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    SET CONTENT OF S TO FLOAT-NOT-A-NUMBER-SIGNALING
    MOVE S TO T
    IF T IS FLOAT-NOT-A-NUMBER-SIGNALING
        DISPLAY "SAME USAGE UNCHANGED"
    ELSE
        DISPLAY "SAME USAGE CHANGED"
    END-IF
    MOVE S3 TO X5
    DISPLAY "SIGN [" X5 "]"
    MOVE "45" TO N3
    DISPLAY "LITERAL " GN
    MOVE X40 TO R31
    DISPLAY "ITEM 40 " GR
    MOVE 0 TO R31
    MOVE "1234567890123456789012345678901234567890" TO R31
    DISPLAY "LITERAL 40 " GR
    MOVE 1 TO T
    MOVE D TO T
    IF T = 0
        DISPLAY "UNDERFLOW ZERO"
    ELSE
        DISPLAY "UNDERFLOW NOT ZERO"
    END-IF
    STOP RUN.
