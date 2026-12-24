*>--- conformance-case
*> id: sort_merge_file_association_2023
*> rules: [GR-14.9.40.4-6]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.40.4 GR6: "Additional rules affecting the execution of the SORT statement are given in 12.4.5, File control
*> entry, General rules 3 and 4." §2023:12.4.5.3 GR3: the association of a file connector to the physical file of literal-1
*> "occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced file-name-1".
*> IN1 is opened by SORT alone; W writes the physical file of the same literal, twice. OUT1 is opened by SORT alone; R reads
*> the physical file of its literal. Each SORT is to find what W wrote last and leave its result for R.
*> GR4, the USING phrase of the ASSIGN clause, leaves the content of its data item to the implementor, so it is not here.
*> Fails if a SORT reads the file as it was when an earlier SORT was executed, or writes to another file than R reads.
IDENTIFICATION DIVISION.
PROGRAM-ID. SORTASSOC23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W ASSIGN TO "sassoci.dat".
    SELECT IN1 ASSIGN TO "sassoci.dat".
    SELECT OUT1 ASSIGN TO "sassoco.dat".
    SELECT R ASSIGN TO "sassoco.dat".
    SELECT SF ASSIGN TO "sassocw.dat".
DATA DIVISION.
FILE SECTION.
FD W.
01 W-REC PIC 9.
FD IN1.
01 IN1-REC PIC 9.
FD OUT1.
01 OUT1-REC PIC 9.
FD R.
01 R-REC PIC 9.
SD SF.
01 S-REC PIC 9.
WORKING-STORAGE SECTION.
01 E PIC X.
01 T PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT W
    MOVE 3 TO W-REC WRITE W-REC
    MOVE 1 TO W-REC WRITE W-REC
    CLOSE W
    SORT SF ON ASCENDING KEY S-REC USING IN1 GIVING OUT1
    PERFORM SHOW-R
    OPEN OUTPUT W
    MOVE 7 TO W-REC WRITE W-REC
    MOVE 5 TO W-REC WRITE W-REC
    MOVE 9 TO W-REC WRITE W-REC
    CLOSE W
    SORT SF ON ASCENDING KEY S-REC USING IN1 GIVING OUT1
    PERFORM SHOW-R
    STOP RUN.
SHOW-R.
    OPEN INPUT R
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
        READ R
            AT END MOVE "Y" TO E
            NOT AT END MOVE R-REC TO T DISPLAY T
        END-READ
    END-PERFORM
    CLOSE R
    DISPLAY "END".
