*>--- conformance-case
*> id: pb8072_odo_object_implicitly_subject
*> rules: [SR-12.4.6.3.3-8, SR-12.4.6.3.3-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.3.3 SR9: the data items specified in the record clauses "are automatically subject to the APPLY COMMIT
*> clause", and SR8 admits an item "already subject to the same or another APPLY COMMIT clause", so T may be
*> named without RL.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC11.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a3.dat" ORGANIZATION SEQUENTIAL FILE STATUS IS FS.
I-O-CONTROL.
    APPLY COMMIT ON F T.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING FROM 1 TO 5 DEPENDING ON RL.
01 R PIC X(5).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RL PIC 9 VALUE 3.
01 T. 05 TE PIC X OCCURS 1 TO 5 DEPENDING ON RL VALUE "A".
PROCEDURE DIVISION.
    MOVE "ABC" TO T
    COMMIT
    MOVE 5 TO RL MOVE "ZZZZZ" TO T
    ROLLBACK
    DISPLAY T RL
    STOP RUN.
