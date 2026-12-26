*>--- conformance-case
*> id: assign_using_in_sort_and_merge
*> rules: [GR-12.4.5.3-3, 2014-GR-12.4.4.3-3, 2002-GR-12.3.4.3-3, 2014-FMT-12.4.4.1, FMT-12.4.5.1,
*>    SR-12.4.5.2-3, 2002-SR-12.3.4.2-3, 2014-SR-12.4.4.2-3,
*>    2002-FMT-12.3.4.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.4.5.3 GR3 (§2014:12.4.4.3 GR3 and §2002:12.3.4.3 GR3 the same): the association of a file "occurs at the time of
*> execution of an OPEN, SORT, or MERGE statement", and with the USING phrase it is with the "physical file identified by the
*> content of the data item referenced by data-name-1". Two SORT statements name the same files, and the contents of IN-NAME and
*> OUT-NAME are changed between them, so the first one sorts file 1 into file 3 and the second one file 2 into file 4. The MERGE
*> then takes the files 3 and 4 through such data items, and gives file 5.
*> Fails if a SORT or a MERGE takes the name of an earlier association.
IDENTIFICATION DIVISION.
PROGRAM-ID. S02ASGSM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "S02ASGWK".
    SELECT IN-F ASSIGN USING IN-NAME ORGANIZATION IS SEQUENTIAL RESERVE 2 AREAS.
    SELECT IN-G ASSIGN USING IN-NAME-2 ORGANIZATION IS SEQUENTIAL.
    SELECT OUT-F ASSIGN USING OUT-NAME ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC.
   05 S-KEY PIC 9(3).
FD IN-F.
01 I-REC PIC X(3).
FD IN-G.
01 G-REC PIC X(3).
FD OUT-F.
01 O-REC PIC X(3).
WORKING-STORAGE SECTION.
01 IN-NAME PIC X(12).
01 IN-NAME-2 PIC X(12).
01 OUT-NAME PIC X(12).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "S02ASG1.DAT" TO OUT-NAME
    OPEN OUTPUT OUT-F
    MOVE "300" TO O-REC
    WRITE O-REC
    MOVE "100" TO O-REC
    WRITE O-REC
    CLOSE OUT-F
    MOVE "S02ASG2.DAT" TO OUT-NAME
    OPEN OUTPUT OUT-F
    MOVE "400" TO O-REC
    WRITE O-REC
    MOVE "200" TO O-REC
    WRITE O-REC
    CLOSE OUT-F
    MOVE "S02ASG1.DAT" TO IN-NAME
    MOVE "S02ASG3.DAT" TO OUT-NAME
    PERFORM SORT-P
    MOVE "S02ASG2.DAT" TO IN-NAME
    MOVE "S02ASG4.DAT" TO OUT-NAME
    PERFORM SORT-P
    MOVE "S02ASG3.DAT" TO IN-NAME
    PERFORM SHOW-P
    MOVE "S02ASG4.DAT" TO IN-NAME
    PERFORM SHOW-P
    MOVE "S02ASG3.DAT" TO IN-NAME-2
    MOVE "S02ASG5.DAT" TO OUT-NAME
    MERGE SF ON ASCENDING KEY S-KEY USING IN-F IN-G GIVING OUT-F
    MOVE "S02ASG5.DAT" TO IN-NAME
    PERFORM SHOW-P
    STOP RUN.
SORT-P.
    SORT SF ON ASCENDING KEY S-KEY USING IN-F GIVING OUT-F.
SHOW-P.
    DISPLAY "FILE " IN-NAME (7:1)
    OPEN INPUT IN-F
    PERFORM 5 TIMES
        READ IN-F
            AT END EXIT PERFORM
            NOT AT END DISPLAY "  " I-REC
        END-READ
    END-PERFORM
    CLOSE IN-F.
