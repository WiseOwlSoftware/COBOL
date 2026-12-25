*>--- conformance-case
*> id: 2002-GR-13_16_41_3-19
*> rules: [2002-GR-13.16.41.3-19, 2014-GR-13.18.43.3-19,
*>    GR-13.18.43.4-19, GR-13.18.43.4-18, 2014-GR-13.18.43.3-18,
*>    2002-GR-13.16.41.3-18]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2002:13.16.41.3 GR19: "If the number of bytes in the logical record to be written is less than integer-4 or greater
*> than integer-5, the following occurs". §2002:13.16.41.3 GR19a: "If a REWRITE or WRITE statement is being executed,
*> the EC-I-O-LOGIC-ERROR exception condition is set to exist and the execution of the REWRITE or WRITE statement is
*> unsuccessful". The clause is RECORD CONTAINS 5 TO 60 CHARACTERS. A record of 6 characters is written, one of 61 and
*> one of 1 are not. The USE procedure displays the first digit of the I-O status, 4, which is the class of
*> EC-I-O-LOGIC-ERROR (§2002:14.5.12.1.5 Table 14), and resumes, because what follows a fatal condition without it is
*> the implementor's (§2002:9.1.12). The file then holds one record.
*> A compiler that truncates the long record or pads the short one displays no UNSUCCESSFUL line for it and counts it.
*> The later texts have the same rule: §2014:13.18.43.3 GR19, §2023:13.18.43.4 GR19.
IDENTIFICATION DIVISION.
PROGRAM-ID. F3OVER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F3 ASSIGN TO "F3OVER.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F3 RECORD CONTAINS 5 TO 60 CHARACTERS.
01 R-IN PIC X(6).
01 R-LONG PIC X(61).
01 R-SHORT PIC X.
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 N PIC 9 VALUE 0.
01 NE PIC Z9.
01 E PIC X VALUE "N".
PROCEDURE DIVISION.
DECLARATIVES.
F3-ERR SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON F3.
F3-P.
    DISPLAY "UNSUCCESSFUL " ST (1:1)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F3
    MOVE "INSIDE" TO R-IN
    WRITE R-IN
    DISPLAY "IN RANGE " ST
    MOVE ALL "L" TO R-LONG
    WRITE R-LONG
    MOVE "S" TO R-SHORT
    WRITE R-SHORT
    CLOSE F3
    OPEN INPUT F3
    PERFORM UNTIL E = "Y"
        READ F3 AT END MOVE "Y" TO E NOT AT END ADD 1 TO N END-READ
    END-PERFORM
    CLOSE F3
    MOVE N TO NE
    DISPLAY "RECORDS " NE
    STOP RUN.
