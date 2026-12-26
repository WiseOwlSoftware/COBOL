*>--- conformance-case
*> id: open_optional_file_that_is_present
*> rules: [2002-GR-14.8.26.3-15, 2014-GR-14.9.26.3-15, GR-14.9.27.4-17,
*>    GR-14.9.27.4-13, GR-14.9.27.4-4,
*>    2014-GR-14.9.26.3-11,
*>    2002-GR-14.8.26.3-11]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-34]
*> source-format: free
*>---
*> §2023:14.9.27.4 GR17 (§2014:14.9.26.3 GR15, §2002:14.8.26.3 GR15): OPEN EXTEND and OPEN I-O of an optional file create
*> it, "as if" by OPEN OUTPUT and CLOSE, only where it "is not present". F is optional and present: it holds REC-A. OPEN
*> I-O finds that record and OPEN EXTEND adds REC-B after it, each with the I-O status 00 (05 would say that the file was
*> not present, §2023:9.1.13.2 rule 4). A compiler that creates every optional file anew loses REC-A at the first OPEN, or
*> at the second.
*> §2023:14.9.27.4 GR4, Table 18: OPEN I-O and OPEN EXTEND of an optional file that is available are each a "Normal open".
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNPRES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL F ASSIGN TO "opnpres.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "REC-A" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN I-O F
    DISPLAY "I-O " ST
    READ F
        AT END DISPLAY "EMPTY"
        NOT AT END DISPLAY F-REC
    END-READ
    CLOSE F
    OPEN EXTEND F
    DISPLAY "EXTEND " ST
    MOVE "REC-B" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN INPUT F
    PERFORM 3 TIMES
        READ F
            AT END DISPLAY "END"
            NOT AT END DISPLAY F-REC
        END-READ
    END-PERFORM
    CLOSE F
    STOP RUN.
