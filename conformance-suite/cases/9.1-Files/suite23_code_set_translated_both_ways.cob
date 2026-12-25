*>--- conformance-case
*> id: suite23_code_set_translated_both_ways
*> rules: [GR-9.1.1-p6, GR-13.18.13.4-6, GR-8.3.2.3.3-p1, 2014-GR-8.3.1.1.2.2-p1, 2002-GR-8.3.1.1.2.2-p1, DOC-A.3-27]
*> accept: {from: 2002}
*> requires: [A.3-15, A.3-27]
*> source-format: free
*>---
*> §2023:9.1.1: "When a logical record is transferred to or from a physical unit, any translation required by
*> the presence of a CODE-SET or FORMAT clause in the file description is accomplished."
*> The file has the coded character set of SUITE-CODE-NAME, in which the letters A and B and the digits 1 and 2
*> have other codes than in the native one. §2023:13.18.13.4 GR6: on output each native character is replaced
*> with its associated one, and on input the character from the medium is replaced with the native one. So each
*> record comes back as it was written.
*> The connector RW has no CODE-SET clause, so "the native character set is assumed for data on the external
*> media" (§2023:13.18.13.4 GR7) and nothing is replaced: its first record is not the one written. Where the
*> implementor validates the coded character set of the file, the OPEN of RW gives the status 39 instead
*> (§2023:14.9.27.4 GR10). Either way the medium has the other codes, and the program prints the same line.
*> Fails if the translation is made on output or on input only: the characters read are other ones. Fails if the
*> clause is ignored: RW gets the record as it was written.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CSBW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET OTHER-SET IS SUITE-CODE-NAME.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQ ASSIGN TO "S23CSBWS.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT RW ASSIGN TO "S23CSBWS.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD SQ CODE-SET IS OTHER-SET.
01 SQ-REC PIC X(8).
FD RW.
01 RW-REC PIC X(8).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON RW.
USE-P.
    IF ST = "39" DISPLAY "OTHER CODES ON THE MEDIUM" ELSE DISPLAY "STATUS " ST END-IF
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT SQ
    MOVE "ABC 0129" TO SQ-REC
    WRITE SQ-REC
    MOVE "XYZ 3478" TO SQ-REC
    WRITE SQ-REC
    CLOSE SQ
    OPEN INPUT SQ
    READ SQ AT END MOVE "NONE" TO SQ-REC END-READ
    DISPLAY "[" SQ-REC "]"
    READ SQ AT END MOVE "NONE" TO SQ-REC END-READ
    DISPLAY "[" SQ-REC "]"
    CLOSE SQ
    OPEN INPUT RW
    READ RW AT END MOVE "ABC 0129" TO RW-REC END-READ
    IF RW-REC = "ABC 0129" DISPLAY "NATIVE CODES ON THE MEDIUM"
    ELSE DISPLAY "OTHER CODES ON THE MEDIUM" END-IF
    CLOSE RW
    STOP RUN.
