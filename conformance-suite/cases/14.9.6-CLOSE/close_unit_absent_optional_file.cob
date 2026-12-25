*>--- conformance-case
*> id: close_unit_absent_optional_file
*> rules: [GR-14.9.6.4-6, 2014-GR-14.9.6.3-6, 2002-GR-14.8.6.3-6,
*>    2002-FMT-12.3.4.1]
*> accept: {from: 2002}
*> requires: [A.3-28]
*> source-format: free
*>---
*> §2023:14.9.6.4 GR6 (§2014:14.9.6.3 GR6, §2002:14.8.6.3 GR6): when the file position indicator shows "that an
*> optional input file is not present, no end-of-file or unit processing is performed for the file and the file
*> position indicator and the current volume pointer are unchanged."
*> The file is absent: OPEN INPUT gives 05. CLOSE UNIT leaves the file open and the indicator as it is, so the
*> READ statement finds the at end condition, 10. Whether the status of CLOSE UNIT is 00 or 07 is not shown, only
*> its class.
*> A compiler that closes the file at CLOSE UNIT gives READ the status 47 and displays no line AT END.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLUABS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL F ASSIGN TO "cluabs.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
M-P.
    OPEN INPUT F
    DISPLAY "OPEN " ST
    CLOSE F UNIT
    DISPLAY "CLOSE UNIT CLASS " ST (1:1)
    READ F
        AT END DISPLAY "AT END " ST
        NOT AT END DISPLAY "A RECORD"
    END-READ
    CLOSE F
    DISPLAY "CLOSE " ST
    STOP RUN.
