*>--- conformance-case
*> id: GR-14_9_10_4-17
*> rules: [GR-14.9.10.4-16, GR-14.9.10.4-17]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.10.4 GR17: "If the storage medium for the file does not allow file deletion", DELETE FILE is unsuccessful
*> with status 37. Which media there are is the implementor's: WiseOwl COBOL's files are files of the host's file system, a
*> medium that allows deletion, so the statement is successful for each organization. GR16 gives the same status when "insufficient authority exists to
*> delete the file"; the operating system grants it to the run unit for the files that it wrote, and no COBOL source takes it away. Both
*> rows are ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. DELMED23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "DELMED23S.DAT" ORGANIZATION SEQUENTIAL FILE STATUS ST.
    SELECT L ASSIGN TO "DELMED23L.DAT" ORGANIZATION LINE SEQUENTIAL FILE STATUS ST.
    SELECT R ASSIGN TO "DELMED23R.DAT" ORGANIZATION RELATIVE FILE STATUS ST.
    SELECT I ASSIGN TO "DELMED23I.DAT" ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY IK FILE STATUS ST.
DATA DIVISION.
FILE SECTION.
FD S.
01 SR PIC X(4).
FD L.
01 LR PIC X(4).
FD R.
01 RR PIC X(4).
FD I.
01 IR.
   05 IK PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT S L R I
    CLOSE S L R I
    DELETE FILE S
    DISPLAY "SEQUENTIAL " ST
    DELETE FILE L
    DISPLAY "LINE SEQUENTIAL " ST
    DELETE FILE R
    DISPLAY "RELATIVE " ST
    DELETE FILE I
    DISPLAY "INDEXED " ST
    STOP RUN.
