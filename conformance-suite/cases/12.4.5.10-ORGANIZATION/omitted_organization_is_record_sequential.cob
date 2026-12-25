*>--- conformance-case
*> id: omitted_organization_is_record_sequential
*> rules: [GR-12.4.5.10.3-6]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:12.4.5.10.3 GR6: "When the ORGANIZATION clause is not specified, sequential organization with the RECORD SEQUENTIAL phrase
*> is implied." W has no ORGANIZATION clause and writes two records; R names the same physical file with ORGANIZATION IS RECORD
*> SEQUENTIAL and reads them, then the end of the file. The organization is fixed when the file is created (GR1).
*> Fails if the implied organization is another one, LINE SEQUENTIAL included: its file does not read as two such records.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23ORGOM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W ASSIGN TO "S23ORGOM.DAT".
    SELECT R ASSIGN TO "S23ORGOM.DAT" ORGANIZATION IS RECORD SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD W.
01 W-REC PIC X(4).
FD R.
01 R-REC PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT W
    MOVE "AAAA" TO W-REC
    WRITE W-REC
    MOVE "BB" TO W-REC
    WRITE W-REC
    CLOSE W
    OPEN INPUT R
    READ R AT END DISPLAY "LOST" END-READ
    DISPLAY "(" R-REC ")"
    READ R AT END DISPLAY "LOST" END-READ
    DISPLAY "(" R-REC ")"
    READ R AT END DISPLAY "AT END" END-READ
    CLOSE R
    STOP RUN.
