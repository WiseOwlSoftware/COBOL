*>--- conformance-case
*> id: 2002-GR-13_16_41_3-2
*> rules: [2002-GR-13.16.41.3-2, 2014-GR-13.18.43.3-2, GR-13.18.43.4-2,
*>    2002-SR-13.3.4.2-5, 2014-SR-13.4.4.2-5, SR-13.4.5.3-6,
*>    GR-13.18.43.4-6, 2002-GR-13.16.41.3-6, 2014-GR-13.18.43.3-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:13.16.41.3 GR2: "The implicit or explicit RECORD clause specifies the size of records in the record area". The
*> record descriptions have 4 characters and the RECORD clauses say 80, so each WRITE statement writes a record of 80
*> characters, and a file description with the same clause reads two records.
*> A compiler that takes the size from the record descriptions writes 8 characters: the reader finds no record of 80
*> characters, or one record in which the second is a part of the first. How the record lies on the storage medium is
*> the implementor's.
*> The later texts have the same rule: §2014:13.18.43.3 GR2, §2023:13.18.43.4 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECAREA2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FW ASSIGN TO "RECAREA2.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FR ASSIGN TO "RECAREA2.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FW RECORD CONTAINS 80 CHARACTERS.
01 W-REC PIC X(4).
FD FR RECORD CONTAINS 80 CHARACTERS.
01 R-REC PIC X(4).
WORKING-STORAGE SECTION.
01 E PIC X VALUE "N".
01 N PIC 99 VALUE 0.
01 NE PIC Z9.
PROCEDURE DIVISION.
    OPEN OUTPUT FW
    MOVE "AAAA" TO W-REC
    WRITE W-REC
    MOVE "BBBB" TO W-REC
    WRITE W-REC
    CLOSE FW
    OPEN INPUT FR
    PERFORM UNTIL E = "Y"
        READ FR
            AT END MOVE "Y" TO E
            NOT AT END
                ADD 1 TO N
                DISPLAY "REC " R-REC
        END-READ
    END-PERFORM
    CLOSE FR
    MOVE N TO NE
    DISPLAY "COUNT " NE
    STOP RUN.
