*>--- conformance-case
*> id: open_has_the_authority_for_its_own_files
*> rules: [GR-14.9.27.4-3]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.27.4 GR3: "If the file associated with file-name-1 is present and insufficient authority exists to open the file", the
*> OPEN is unsuccessful with status 37. The operating system grants the authority for the files that the run unit wrote, and no
*> COBOL source takes it away, so each mode opens them with 00. The refusal is shown by the unit tests of
*> FileAuthorityPresenceTests. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNAUT23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "OPNAUT23.DAT" ORGANIZATION SEQUENTIAL FILE STATUS ST.
DATA DIVISION.
FILE SECTION.
FD S.
01 SR PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT S
    DISPLAY "OUTPUT " ST
    MOVE "MINE" TO SR
    WRITE SR
    CLOSE S
    OPEN INPUT S
    DISPLAY "INPUT " ST
    CLOSE S
    OPEN I-O S
    DISPLAY "I-O " ST
    CLOSE S
    OPEN EXTEND S
    DISPLAY "EXTEND " ST
    CLOSE S
    STOP RUN.
