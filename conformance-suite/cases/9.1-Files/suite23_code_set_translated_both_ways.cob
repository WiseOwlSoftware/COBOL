*>--- conformance-case
*> id: suite23_code_set_translated_both_ways
*> rules: [GR-9.1.1-p6, GR-13.18.13.4-6]
*> accept: {from: 2023}
*> requires: [A.3-15, A.3-27]
*> source-format: free
*>---
*> §2023:9.1.1: "When a logical record is transferred to or from a physical unit, any translation required by
*> the presence of a CODE-SET or FORMAT clause in the file description is accomplished."
*> The file has the coded character set of SUITE-CODE-NAME, whose letters and digits stand in another order
*> than the native ones, so that they have other codes. §2023:13.18.13.4 GR6: on output each native character
*> is replaced with its associated one, and on input the character from the medium is replaced with the native
*> one. So each record comes back as it was written.
*> Fails if the translation is made on output or on input only: the characters read are other ones.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CSBW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET OTHER-SET IS SUITE-CODE-NAME.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQ ASSIGN TO "S23CSBWS.DAT" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQ CODE-SET IS OTHER-SET.
01 SQ-REC PIC X(8).
PROCEDURE DIVISION.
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
    STOP RUN.
