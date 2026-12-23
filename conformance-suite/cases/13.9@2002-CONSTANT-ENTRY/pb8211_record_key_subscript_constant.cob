*>--- conformance-case
*> id: pb8211_record_key_subscript_constant
*> rules: [2002-SR-13.9.2-2, 2002-SR-12.3.4.12.2-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8211. ISO/IEC 1989:2002 lets the RECORD KEY clause name a subscripted item (§2002:12.3.4.12.2 SR1), the subscript an
*> integer literal, and §2002:13.9.2 SR2: "Constant-name-1 may be used anywhere that a format specifies a literal of the class and
*> category of constant-name-1".
*> The key is the second occurrence, and the first occurrences of the two records are in the other order: START and READ position
*> on it. Why it can fail: the constant-name is refused as a subscript that is no integer literal, or the key is the first
*> occurrence.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8211K.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8211k.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC RECORD KEY IS K(SECOND-ONE).
DATA DIVISION.
FILE SECTION.
FD F.
01 REC.
    05 K PIC XX OCCURS 3.
WORKING-STORAGE SECTION.
01 SECOND-ONE CONSTANT AS 2.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "AAZZ11" TO REC. WRITE REC INVALID KEY DISPLAY "BAD 1" END-WRITE.
    MOVE "BBCC22" TO REC. WRITE REC INVALID KEY DISPLAY "BAD 2" END-WRITE.
    CLOSE F.
    OPEN INPUT F.
    READ F NEXT RECORD AT END DISPLAY "BAD 3" END-READ.
    DISPLAY REC.
    MOVE "ZZ" TO K(SECOND-ONE).
    START F KEY IS EQUAL TO K(SECOND-ONE) INVALID KEY DISPLAY "BAD 4" END-START.
    READ F NEXT RECORD AT END DISPLAY "BAD 5" END-READ.
    DISPLAY REC.
    CLOSE F.
    STOP RUN.
