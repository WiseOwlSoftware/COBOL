*>--- conformance-case
*> id: pb5922-locale-time-short-argument
*> rules: [2002-AR-15.42.2-1, 2014-AR-15.49.2-1]
*> source-format: free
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
