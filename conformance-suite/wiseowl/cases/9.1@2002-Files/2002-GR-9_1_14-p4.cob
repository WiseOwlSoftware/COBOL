*>--- conformance-case
*> id: 2002-GR-9_1_14-p4
*> rules: [2002-GR-9.1.14-p4, GR-9.1.15-p3, GR-9.1.15-p4]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:9.1.14 p4: "A shared physical file shall reside on a device that allows concurrent access to the file. The
*> implementor shall specify which devices allow concurrent access to a physical file." WiseOwl COBOL's determination
*> (docs/conformance/10/2002-DOC-B.1-40.md): every device does. Two file connectors with SHARING WITH ALL OTHER hold one
*> disk file open at the same time, and each reads its record.
*> §2023:9.1.15 says the same of the devices. Of the file sharing of other facilities it says that "their interaction with
*> COBOL file sharing is defined by the implementor": WiseOwl COBOL shares by a host lock (docs/conformance/7/DOC-A.1-75.md),
*> under which the two connectors stand here, and TheFileLockIsTheSharingMode_MeasuredFromOutsideTheConnector reads that lock
*> as another facility does. The rows are ruled implementor-only (conformance-suite/implementor-only.json); this test pins
*> the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHRDEV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SHRDEV.DAT"
        ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS S1.
    SELECT F2 ASSIGN TO "SHRDEV.DAT"
        ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER
        LOCK MODE IS MANUAL
        FILE STATUS IS S2.
DATA DIVISION.
FILE SECTION.
FD  F1.
01  R1 PIC X(10).
FD  F2.
01  R2 PIC X(10).
WORKING-STORAGE SECTION.
01  S1 PIC XX.
01  S2 PIC XX.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE "SHARED-REC" TO R1
    WRITE R1
    CLOSE F1
    OPEN INPUT F1
    OPEN INPUT F2
    DISPLAY "OPEN " S1 " " S2
    READ F1
    DISPLAY "READ " S1 " " R1
    READ F2
    DISPLAY "READ " S2 " " R2
    CLOSE F1 F2
    STOP RUN.
