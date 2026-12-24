*>--- conformance-case
*> id: suite23_merge_file_merge_and_return
*> rules: [GR-9.1.20-p1, SR-9.1.20-p2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.20: "A merge file is a collection of records to be merged by a MERGE statement. The rules for
*> blocking and for allocation of internal storage are peculiar to the MERGE statement. ... A merge file, then,
*> can be considered as an internal file that is created from input files by combining them (MERGE statement)
*> as the file is made available (RETURN statement) to the output file." "A merge file is named by a file
*> control entry and is described by a sort-merge file description entry. The only statements that may
*> reference a merge file are the RETURN and MERGE statements."
*> MF is named by a file control entry, described by an SD entry, and referenced by MERGE and RETURN alone.
*> The keys of IN1 are 1 4, those of IN2 are 2 3 5, so RETURN makes 1 2 3 4 5 available. The input files are
*> not changed: the program reads the first record of each again.
*> Fails if the input files are put one after the other (1 4 2 3 5) or in any other order, or if one of them
*> is not combined.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23MERG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IN1 ASSIGN TO "S23MERG1.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT IN2 ASSIGN TO "S23MERG2.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT MF ASSIGN TO "S23MERGW.DAT".
DATA DIVISION.
FILE SECTION.
FD IN1.
01 IN1-REC PIC X(3).
FD IN2.
01 IN2-REC PIC X(3).
SD MF.
01 MF-REC.
    05 MF-KEY PIC 9.
    05 MF-TXT PIC X(2).
WORKING-STORAGE SECTION.
01 EOF-SW PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT IN1 IN2
    MOVE "1-A" TO IN1-REC
    WRITE IN1-REC
    MOVE "4-A" TO IN1-REC
    WRITE IN1-REC
    MOVE "2-B" TO IN2-REC
    WRITE IN2-REC
    MOVE "3-B" TO IN2-REC
    WRITE IN2-REC
    MOVE "5-B" TO IN2-REC
    WRITE IN2-REC
    CLOSE IN1 IN2
    MERGE MF ON ASCENDING KEY MF-KEY USING IN1 IN2 OUTPUT PROCEDURE IS OUT-P
    OPEN INPUT IN1 IN2
    READ IN1 AT END MOVE "END" TO IN1-REC END-READ
    READ IN2 AT END MOVE "END" TO IN2-REC END-READ
    DISPLAY "STILL " IN1-REC " " IN2-REC
    CLOSE IN1 IN2
    STOP RUN.
OUT-P.
    PERFORM UNTIL EOF-SW = "Y"
        RETURN MF
            AT END MOVE "Y" TO EOF-SW
            NOT AT END DISPLAY MF-REC
        END-RETURN
    END-PERFORM.
