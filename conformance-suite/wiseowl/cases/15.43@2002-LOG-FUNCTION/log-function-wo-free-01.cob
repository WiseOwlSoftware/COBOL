*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5922-log-alphanumeric-argument
*> rules: [2002-AR-15.43.2-1]
*> portable: unverified
*>---
*> kb/Work PB5922. §2002:15.43.2 AR1: "Argument-1 shall be of class numeric." An alphanumeric item is not numeric, so
*> the LOG function refuses it at COBOL-2002 (COBOL1627, citing the 2002 rule).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5922LOG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4) VALUE "ABCD".
01 R PIC 9(4)V9(4).
PROCEDURE DIVISION.
    COMPUTE R = FUNCTION LOG (A).
    STOP RUN.
