*>--- conformance-case
*> id: suite23_no_record_delimiter_lengths
*> rules: [GR-12.4.5.11.4-5]
*> accept: {from: 2023}
*> requires: [A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.11.4 GR5: "If the RECORD DELIMITER clause is not specified, the method used for determining the length
*> of a variable-length record is specified by the implementor."
*> The method is the implementor's; that there is one is not. The file has no RECORD DELIMITER clause and its
*> records have the lengths 2, 7, 1 and 4. After a READ statement data-name-1 of the RECORD VARYING clause has the number
*> of character positions of the record just read (§2023:13.18.44.4), so each READ shows the length that the
*> record was written with. One record ends in a space and one is a space alone, and both keep their length.
*> Fails if a length is not found again: a fixed length, a length without the last spaces, or two records in one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NRDL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23NRDL.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 7 CHARACTERS DEPENDING ON LEN.
01 F-REC PIC X(7).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 LEN PIC 9 VALUE 0.
01 LEN-E PIC Z.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE 2 TO LEN
    MOVE "AB" TO F-REC
    WRITE F-REC
    MOVE 7 TO LEN
    MOVE "SEVEN C" TO F-REC
    WRITE F-REC
    MOVE 1 TO LEN
    MOVE SPACES TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN EXTEND F
    MOVE 4 TO LEN
    MOVE "XYZ " TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN INPUT F
    PERFORM 4 TIMES
        MOVE 0 TO LEN
        READ F AT END DISPLAY "NO RECORD" END-READ
        IF LEN > 0
            MOVE LEN TO LEN-E
            DISPLAY LEN-E " (" F-REC(1:LEN) ") " ST
        END-IF
    END-PERFORM
    READ F AT END DISPLAY "AT END" END-READ
    CLOSE F
    STOP RUN.
