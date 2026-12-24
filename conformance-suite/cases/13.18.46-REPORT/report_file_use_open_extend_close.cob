*>--- conformance-case
*> id: report_file_use_open_extend_close
*> rules: [SR-13.18.46.3-3, 2002-SR-13.16.44.2-3, 2014-SR-13.18.46.2-3]
*> accept: {from: 2002}
*> requires: [A.3-34, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.46.3 SR3 (2002 13.16.44.2 SR3, 2014 13.18.46.2 SR3): the subject of a file description entry with a REPORT clause "may be
*> referenced in the procedure division only by" the USE, CLOSE and OPEN statements, the OPEN "with the OUTPUT or EXTEND phrase",
*> and from 2023 the WHEN phrase of a PERFORM statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. REPUSE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "repuse.txt" FILE STATUS ST.
DATA DIVISION.
FILE SECTION.
FD F REPORT IS RA.
WORKING-STORAGE SECTION.
01 ST PIC XX.
REPORT SECTION.
RD RA.
01 A1 TYPE DE LINE PLUS 1.
   02 COLUMN 1 PIC X VALUE "a".
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON F.
D1P.
    DISPLAY "DECL " ST.
END DECLARATIVES.
M SECTION.
P1.
    OPEN OUTPUT F DISPLAY ST
    CLOSE F DISPLAY ST
    OPEN EXTEND F DISPLAY ST
    CLOSE F DISPLAY ST
    STOP RUN.
