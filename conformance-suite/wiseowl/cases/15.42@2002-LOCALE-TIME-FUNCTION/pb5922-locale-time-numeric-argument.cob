*>--- conformance-case
*> id: pb5922-locale-time-numeric-argument
*> rules: [2002-AR-15.42.2-1, 2014-AR-15.49.2-1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB5922. §2002:15.42.2 AR1: "Argument-1 shall be of class alphanumeric or national and shall be 6 character
*> positions in length." A numeric item is neither, so the LOCALE-TIME function refuses it at COBOL-2002 (COBOL1627,
*> citing the 2002 rule).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5922LT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(6) VALUE 123456.
01 R PIC X(40).
PROCEDURE DIVISION.
    MOVE FUNCTION LOCALE-TIME (N) TO R.
    STOP RUN.
