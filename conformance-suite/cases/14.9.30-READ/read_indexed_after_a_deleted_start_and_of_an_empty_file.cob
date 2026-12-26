*>--- conformance-case
*> id: read_indexed_after_a_deleted_start_and_of_an_empty_file
*> rules: [GR-14.9.30.4-21]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-32, A.3-39]
*> source-format: free
*>---
*> §2023:14.9.30.4 GR21, the rules of an indexed file, d) after a successful OPEN or START statement:
*> 2. "If PREVIOUS is specified and the previous operation on the file was a START statement, the first existing record in the
*> physical file whose key of reference value is less than or equal to the key value in the file position indicator."
*> F has the records 10, 30 and 50. START sets the indicator to 30, and record 30 is deleted: "The file position indicator is
*> not affected by the execution of a DELETE RECORD statement" (§2023:14.9.10.4 GR9). No record has the key 30 any more, so READ
*> PREVIOUS makes the first one below it available, record 10. A compiler that looks for a key equal to the indicator, or for
*> the first one not below it, displays the at end condition or record 50.
*> 3. "If no such record is found ... the at end condition exists": E is created with no record, OPEN INPUT is successful, and the
*> first READ NEXT is at end, status 10. A compiler for which an empty file has no valid position sets 46.
IDENTIFICATION DIVISION.
PROGRAM-ID. RDIXDEL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rdixdelf.dat"
        ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS F-KEY FILE STATUS IS FS.
    SELECT E ASSIGN TO "rdixdele.dat"
        ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS E-KEY FILE STATUS IS ES.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
    05 F-KEY PIC XX.
    05 F-VAL PIC X(5).
FD E.
01 E-REC.
    05 E-KEY PIC XX.
    05 E-VAL PIC X(5).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 ES PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "10TEN" TO F-REC
    WRITE F-REC
    MOVE "30THREE" TO F-REC
    WRITE F-REC
    MOVE "50FIVE" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN I-O F
    MOVE "30" TO F-KEY
    START F KEY IS EQUAL TO F-KEY
    DISPLAY "START " FS
    MOVE "30" TO F-KEY
    DELETE F RECORD
    DISPLAY "DELETE " FS
    READ F PREVIOUS RECORD
        AT END DISPLAY "PREVIOUS AT END " FS
        NOT AT END DISPLAY "PREVIOUS " F-KEY " " F-VAL " " FS
    END-READ
    CLOSE F
    OPEN OUTPUT E
    CLOSE E
    OPEN INPUT E
    DISPLAY "OPEN " ES
    READ E NEXT RECORD
        AT END DISPLAY "NEXT AT END " ES
        NOT AT END DISPLAY "NEXT " E-KEY " " ES
    END-READ
    CLOSE E
    STOP RUN.
