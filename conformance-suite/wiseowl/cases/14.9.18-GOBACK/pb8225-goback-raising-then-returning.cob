*>--- conformance-case
*> id: pb8225-goback-raising-then-returning
*> rules: [GR-14.9.18.4-3, 2014-GR-14.9.17.3-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8225. The RETURNING phrase of GOBACK is a WiseOwl COBOL extension (docs/conformance/3.2/goback-returning.md): the
*> general format is GOBACK [ raising-phrase | status-phrase ] (§2023:14.9.18.2), and the determination places the extension
*> directly after GOBACK. After the RAISING phrase the word is refused, as every word is that the format does not print there. The
*> control is pb8225_goback_returning_then_raising.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8225B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RC PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "BEFORE"
    GOBACK RAISING EXCEPTION EC-STORAGE-NOT-AVAIL RETURNING RC.
