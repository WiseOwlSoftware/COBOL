*>--- conformance-case
*> id: suite23_reserve_areas
*> rules: [GR-12.4.5.14.3-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.14.3 GR1: "If the RESERVE clause is specified, the number of input-output areas allocated is equal to the
*> value of integer-1. If the RESERVE clause is not specified, the number of input-output areas allocated is
*> specified by the implementor."
*> The number of areas is no part of what a program can read or write: the records that a file gives back are the ones
*> that were written, in the order of its organization, whatever the number is. The same 300 records go through
*> a sequential file with 1 area, one with 5 and one without the clause, and the records 7 and 299 through a relative
*> file with 2 areas and an indexed one with 3, read at random.
*> Fails if a number of areas is refused, or if the records that wait in the areas are lost, repeated or read from the
*> wrong area.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23RSVA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S1 ASSIGN TO "S23RSVA1.DAT" ORGANIZATION IS SEQUENTIAL RESERVE 1 AREA.
    SELECT S5 ASSIGN TO "S23RSVA5.DAT" ORGANIZATION IS SEQUENTIAL RESERVE 5 AREAS.
    SELECT S0 ASSIGN TO "S23RSVA0.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT RL-F ASSIGN TO "S23RSVAR.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM
        RESERVE 2 AREAS.
    SELECT XF ASSIGN TO "S23RSVAX.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM RECORD KEY IS X-KEY
        RESERVE 3 AREAS.
DATA DIVISION.
FILE SECTION.
FD S1.
01 S1-NO PIC 9(3).
FD S5.
01 S5-NO PIC 9(3).
FD S0.
01 S0-NO PIC 9(3).
FD RL-F.
01 R-NO PIC X(3).
FD XF.
01 X-REC.
    05 X-KEY PIC X(3).
    05 X-NO PIC X(3).
WORKING-STORAGE SECTION.
01 NUM PIC 9(3) VALUE 0.
01 N-X REDEFINES NUM PIC X(3).
01 GOOD PIC 9(3) VALUE 0.
01 GOOD-E PIC ZZ9.
01 ENDS PIC 9 VALUE 0.
01 ENDS-E PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT S1 S5 S0 RL-F XF
    PERFORM VARYING NUM FROM 1 BY 1 UNTIL NUM > 300
        MOVE NUM TO S1-NO S5-NO S0-NO
        MOVE N-X TO R-NO X-KEY X-NO
        WRITE S1-NO
        WRITE S5-NO
        WRITE S0-NO
        WRITE R-NO INVALID KEY DISPLAY "REFUSED" END-WRITE
        WRITE X-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    END-PERFORM
    CLOSE S1 S5 S0 RL-F XF
    OPEN INPUT S1 S5 S0 RL-F XF
    PERFORM VARYING NUM FROM 1 BY 1 UNTIL NUM > 300
        READ S1 AT END DISPLAY "END 1" END-READ
        READ S5 AT END DISPLAY "END 5" END-READ
        READ S0 AT END DISPLAY "END 0" END-READ
        IF S1-NO = NUM AND S5-NO = NUM AND S0-NO = NUM
            ADD 1 TO GOOD
        END-IF
    END-PERFORM
    READ S1 AT END ADD 1 TO ENDS END-READ
    READ S5 AT END ADD 1 TO ENDS END-READ
    READ S0 AT END ADD 1 TO ENDS END-READ
    MOVE GOOD TO GOOD-E
    MOVE ENDS TO ENDS-E
    DISPLAY "SEQUENTIAL " GOOD-E " RECORDS, " ENDS-E " FILES AT END"
    MOVE 299 TO NUM
    PERFORM READ-RANDOM
    MOVE 7 TO NUM
    PERFORM READ-RANDOM
    CLOSE S1 S5 S0 RL-F XF
    STOP RUN.
READ-RANDOM.
    READ RL-F INVALID KEY DISPLAY "NOT FOUND" END-READ
    MOVE N-X TO X-KEY
    READ XF INVALID KEY DISPLAY "NOT FOUND" END-READ
    DISPLAY "RELATIVE " R-NO " INDEXED " X-NO.
