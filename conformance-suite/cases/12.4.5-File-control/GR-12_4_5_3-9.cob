*>--- conformance-case
*> id: GR-12_4_5_3-9
*> rules: [GR-12.4.5.3-9, 2014-FMT-12.4.4.1, 2014-GR-12.4.4.3-9]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.3 GR9 and §2014:12.4.4.3 GR9: "The sort-merge format defines a file connector for a sort-merge
*> file."
*> The entry of SORT-FILE has the SELECT and ASSIGN clauses alone, and its file is described by an SD entry. The
*> connector is that of a sort file: RELEASE gives it three records, SORT orders them, RETURN makes them
*> available until the at end condition.
*> Fails if the entry defines no such connector: a record is missing or stays in the order of the RELEASE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRTFC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SORT-FILE ASSIGN TO "SORTWK".
DATA DIVISION.
FILE SECTION.
SD SORT-FILE.
01 SORT-REC.
    05 SORT-KEY PIC 9(3).
    05 SORT-TXT PIC X.
WORKING-STORAGE SECTION.
01 WS-EOF PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-PARA.
    SORT SORT-FILE ON ASCENDING KEY SORT-KEY
        INPUT PROCEDURE IS IN-PROC
        OUTPUT PROCEDURE IS OUT-PROC
    STOP RUN.
IN-PROC.
    MOVE "300C" TO SORT-REC
    RELEASE SORT-REC
    MOVE "100A" TO SORT-REC
    RELEASE SORT-REC
    MOVE "200B" TO SORT-REC
    RELEASE SORT-REC.
OUT-PROC.
    PERFORM UNTIL WS-EOF = "Y"
        RETURN SORT-FILE
            AT END MOVE "Y" TO WS-EOF
            NOT AT END DISPLAY SORT-REC
        END-RETURN
    END-PERFORM
    DISPLAY "AT END".
