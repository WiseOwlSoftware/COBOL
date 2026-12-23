*>--- conformance-case
*> id: report-file-open-input
*> rules: [SR-13.18.46.3-3, 2002-SR-13.16.44.2-3, 2014-SR-13.18.46.2-3]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.46.3 SR3 (2002 13.16.44.2 SR3, 2014 13.18.46.2 SR3): the subject of a file description entry with a REPORT clause "may be
*> referenced in the procedure division only by" the USE, CLOSE and OPEN statements, the OPEN "with the OUTPUT or EXTEND phrase",
*> and from 2023 the WHEN phrase of a PERFORM statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. REPOIN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "repoin.txt" FILE STATUS ST.
DATA DIVISION.
FILE SECTION.
FD F REPORT IS RA.
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 W PIC X(3).
REPORT SECTION.
RD RA.
01 A1 TYPE DE LINE PLUS 1.
   02 COLUMN 1 PIC X VALUE "a".
PROCEDURE DIVISION.
    OPEN INPUT F
    STOP RUN.
