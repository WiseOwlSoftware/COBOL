*>--- conformance-case
*> id: pb347-write-subordinate-item
*> rules: [SR-14.9.51.3-5, 2014-SR-14.9.47.2-5, 2002-SR-14.8.47.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb347-write-subordinate-item-control
*> source-format: free
*>---
*> §2023:14.9.51.3 SR5 (§2014:14.9.47.2 SR5, §2002:14.8.47.2 SR5):
*> "Record-name-1 is the name of a logical record in the file section". IR-DATA
*> is an item of a record, not a record. Accepted, the statement would write 5
*> characters where the record has 8.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB347WSI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IOF ASSIGN TO "pb347-write-subordinate-item.dat"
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
    WRITE IR-DATA *> <<
    CLOSE IOF
    OPEN INPUT IOF
    READ IOF AT END DISPLAY "END" NOT AT END DISPLAY IO-REC END-READ
    CLOSE IOF
    STOP RUN.
