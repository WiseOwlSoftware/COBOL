*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5922-locale-time-numeric-argument
*> rules: [2002-AR-15.42.2-1]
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
*>--- test
*> id: pb5922-locale-time-short-argument
*> rules: [2002-AR-15.42.2-1]
*> portable: unverified
*>---
*> kb/Work PB5922. §2002:15.42.2 AR1: argument-1 "shall be 6 character positions in length". A four-character
*> alphanumeric item is of the right class but the wrong length, so LOCALE-TIME refuses it at COBOL-2002 (COBOL1627).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5922LS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "1234".
01 R PIC X(40).
PROCEDURE DIVISION.
    MOVE FUNCTION LOCALE-TIME (A) TO R.
    STOP RUN.
