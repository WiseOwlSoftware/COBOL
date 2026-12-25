*>--- conformance-case
*> id: record_format_3_size_of_each_description
*> rules: [GR-13.18.43.4-18, 2014-GR-13.18.43.3-18, 2002-GR-13.16.41.3-18, 2002-GR-13.16.41.3-2, 2014-GR-13.18.43.3-2, GR-13.18.43.4-2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
*> §2023:13.18.43.4 GR18: with RECORD CONTAINS 5 TO 60 the integers "refer
*> to the minimum number of bytes in the smallest size record and the
*> maximum number of bytes in the largest size record, respectively.
*> However, in this case, the size of each record is completely defined in
*> the record description entry." The rule is §2014:13.18.43.3 GR18 and
*> §2002:13.16.41.3 GR18.
*> The four entries have 4, 5, 60 and 61 bytes: a table counts with each of
*> its elements and a redefinition not at all. A WRITE statement of a size
*> outside the clause is unsuccessful (GR19), and the USE procedure shows
*> the first digit of the I-O status, the class of EC-I-O-LOGIC-ERROR; one
*> within it is successful. A compiler that takes the size from the clause,
*> or pads each record to the largest, writes the record of 4 bytes; one
*> that counts the redefinition refuses the record of 60. Whether the
*> records of the file are of fixed length is the implementor's (GR17), and
*> the output does not depend on it.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECSIZ3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recsiz3.dat" ORGANIZATION SEQUENTIAL FILE STATUS FS.
DATA DIVISION.
FILE SECTION.
FD  F RECORD CONTAINS 5 TO 60 CHARACTERS.
01  R-4.
    05  PIC X(2) OCCURS 2.
01  R-5.
    05  PIC X(2) OCCURS 2.
    05  PIC X.
01  R-60.
    05  T-60 PIC X(60).
    05  S-60 REDEFINES T-60 PIC X(10) OCCURS 6.
01  R-61.
    05  PIC X(10) OCCURS 6.
    05  PIC X.
WORKING-STORAGE SECTION.
01  FS PIC XX.
01  WHICH PIC X(2).
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
F-ERR-P.
    DISPLAY WHICH " UNSUCCESSFUL " FS (1:1)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "04" TO WHICH
    MOVE "abcd" TO R-4
    WRITE R-4
    MOVE "05" TO WHICH
    MOVE "abcde" TO R-5
    WRITE R-5
    DISPLAY WHICH " STATUS " FS
    MOVE "60" TO WHICH
    MOVE ALL "l" TO R-60
    WRITE R-60
    DISPLAY WHICH " STATUS " FS
    MOVE "61" TO WHICH
    MOVE ALL "m" TO R-61
    WRITE R-61
    CLOSE F
    STOP RUN.
