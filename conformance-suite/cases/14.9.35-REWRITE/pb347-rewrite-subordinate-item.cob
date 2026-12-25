*>--- conformance-case
*> id: pb347-rewrite-subordinate-item
*> rules: [SR-14.9.35.3-1, 2014-SR-14.9.33.2-1, 2002-SR-14.8.33.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb347-rewrite-subordinate-item-control
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2023:14.9.35.3 SR1 (§2014:14.9.33.2 SR1, §2002:14.8.33.2 SR2):
*> "Record-name-1 is the name of a logical record in the file section". IR-DATA
*> is an item of a record, not a record. Accepted, the statement would write 5
*> characters where the record has 8.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB347RSI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IOF ASSIGN TO "pb347-rewrite-subordinate-item.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD IOF.
01 IO-REC.
   05 IR-KEY PIC X(3).
   05 IR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT IOF
    MOVE "AAAaaaaa" TO IO-REC
    WRITE IO-REC
    CLOSE IOF
    OPEN I-O IOF
    READ IOF AT END DISPLAY "END" END-READ
    MOVE "BBBbbbbb" TO IO-REC
    REWRITE IR-DATA *> <<
    CLOSE IOF
    OPEN INPUT IOF
    READ IOF AT END DISPLAY "END" NOT AT END DISPLAY IO-REC END-READ
    CLOSE IOF
    STOP RUN.
