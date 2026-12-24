*>--- conformance-case
*> id: pb9125-max-boolean-argument
*> rules: [AR-15.59.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.59.3 AR1: "Argument-1 shall not be of class boolean,
*> message-tag, object, or pointer, nor shall it be a strongly-typed group
*> item." BO is of class boolean; the literal beside it is of a class that
*> MAX takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9125A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BO PIC 1(5).
01 AN PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX(BO "1") TO AN.
    STOP RUN.
