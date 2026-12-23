*>--- conformance-case
*> id: pb8225_goback_returning_then_raising
*> rules: [GR-14.9.18.4-3, 2014-GR-14.9.17.3-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8225. The RETURNING phrase of GOBACK is a WiseOwl COBOL extension (docs/conformance/3.2/goback-returning.md): the
*> general format is GOBACK [ raising-phrase | status-phrase ] (§2023:14.9.18.2), and the determination places the extension
*> directly after GOBACK. The program is not under the control of a calling runtime element, so the RAISING phrase is ignored
*> (§2023:14.9.18.4 GR3, §2014:14.9.17.3 GR2) and the run unit ends with the exit status 0 that RC holds.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8225A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RC PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "BEFORE"
    GOBACK RETURNING RC RAISING EXCEPTION EC-STORAGE-NOT-AVAIL.
