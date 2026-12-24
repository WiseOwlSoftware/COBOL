*>--- conformance-case
*> id: format_write_longer_than_record_clause_allows
*> rules: [2002-GR-14.8.47.3-14, 2014-GR-14.9.47.3-15]
*> accept: [2002, 2014]
*> requires: [2014-A.4.12]
*> source-format: free
*>---
*> 14.8.47.3 GR14 (2002): "The number of bytes in the runtime representation of literal-1, the data item referenced by identifier-1, or the record referenced by record-name-1 after any
*> changes made to the record length by the FORMAT clause shall not be larger than the largest or smaller than the smallest number of bytes allowed by the RECORD IS VARYING clause
*> ... If this rule is violated, the execution of the WRITE statement is unsuccessful and the I-O status of the write file connector is set to '44'." F has no record description
*> entry (13.16.41.2 SR1 then requires its RECORD clause) and no FORMAT clause: each WRITE FILE writes its FROM item. Two alphanumeric positions are at most 8 bytes: status 00.
*> Nine are at least 9 bytes, more than 8: status 44, and the USE procedure shows it and ends the run unit, before the implementor's choice after a critical status arises.
IDENTIFICATION DIVISION.
PROGRAM-ID. F44a.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f44af.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W-SHORT PIC X(2) VALUE "AB".
01 W-LONG PIC X(9) VALUE "ABCDEFGHI".
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
F-ERR-P.
    DISPLAY "LONG " FS.
    STOP RUN.
END DECLARATIVES.
MAIN SECTION.
M.
    OPEN OUTPUT F.
    WRITE FILE F FROM W-SHORT.
    DISPLAY "SHORT " FS.
    WRITE FILE F FROM W-LONG.
    DISPLAY "NOT REACHED".
    STOP RUN.
