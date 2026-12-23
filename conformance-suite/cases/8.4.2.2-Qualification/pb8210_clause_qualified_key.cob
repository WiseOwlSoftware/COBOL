*>--- conformance-case
*> id: pb8210_clause_qualified_key
*> rules: [SR-8.4.2.2.3-2, 2002-SR-8.4.1.1.2-2, 2014-SR-8.4.1.1.2-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. The control of pb8210-clause-object-property: "A name may be qualified even though it does not need
*> qualification" (§2002:8.4.1.1.2 SR2, §2014:8.4.1.1.2 SR2, §2023:8.4.2.2.3 SR2), so the key K OF REC is the key K.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210K.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210k.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM RECORD KEY IS K OF REC.
DATA DIVISION.
FILE SECTION.
FD F.
01 REC.
    05 K PIC XX.
    05 V PIC X.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "BB2" TO REC. WRITE REC.
    MOVE "AA1" TO REC. WRITE REC.
    CLOSE F.
    OPEN INPUT F.
    MOVE "BB0" TO REC.
    READ F INVALID KEY DISPLAY "NOT FOUND" END-READ.
    DISPLAY V.
    CLOSE F.
    STOP RUN.
