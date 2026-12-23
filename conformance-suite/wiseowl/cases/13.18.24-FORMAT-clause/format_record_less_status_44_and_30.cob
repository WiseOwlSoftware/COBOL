*>--- conformance-case
*> id: format_record_less_status_44_and_30
*> rules: [GR-13.18.24.4-2, GR-13.18.24.4-9, GR-9.1.13.6-1,
*>    2014-GR-14.9.47.3-15]
*> accept: {from: 2002}
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> A file with a FORMAT clause and no record description entry formats each record by the data description entry of the statement's operand (13.18.24.4 GR2c;
*> ISO/IEC 1989:2002 13.16.22.3 GR2 c), and the statement's unsuccessful outcomes are those of a file with a record description entry. WRITE: "The number
*> of bytes in the runtime representation of ... the data item referenced by identifier-1 ... after any changes made to the record length by the FORMAT clause
*> shall not be larger than the largest ... number of bytes allowed by the RECORD IS VARYING clause ... If this rule is violated, the execution of the WRITE
*> statement is unsuccessful and the I-O status of the write file connector is set to '44'" (ISO/IEC 1989:2002 14.8.47.3 GR14). A, two bytes of binary, is
*> six characters of external text (a sign and its five digits, WiseOwl COBOL's representation under GR10, docs/conformance/7/DOC-A.1-84.md), so its WRITE
*> to a file of records of 1 to 4 characters is refused with 44; the three-character literal is written. READ: the literal's text read through the entry
*> of the binary INTO operand has no internal representation, and the READ is unsuccessful with a permanent error, status 30 (9.1.13.6 item 1), through the
*> USE procedure. Why it can fail: the record length measured before formatting (status 00), a value made of the text, or a crash.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMRL44.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMRL44.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 A    PIC S9(4) COMP VALUE -1234.
01 A-IN PIC S9(4) COMP VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
F-ERR-P.
    DISPLAY "USE " FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F.
    WRITE FILE F FROM A.
    DISPLAY "WRITE A " FS.
    WRITE FILE F FROM "QQQ".
    DISPLAY "WRITE LITERAL " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO A-IN.
    DISPLAY "READ " FS.
    CLOSE F.
    STOP RUN.
