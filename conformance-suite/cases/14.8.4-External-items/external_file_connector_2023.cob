*>--- conformance-case
*> id: external_file_connector_2023
*> rules: [GR-14.8.4.4-p1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.8.4.4: "For each external file connector, the rules specified in 12.4.5, File control entry General rule 1
*> apply." §2023:12.4.5.3 GR1: "all file control entries in the run unit that reference this file connector shall have" the
*> same specifications, among them "a) The same specification for the OPTIONAL phrase.", "e) The same organization.", "f) The
*> same access mode." and "h) The same specification of the RELATIVE KEY clause, where data-name-7 references an external data
*> item."
*> The entries of EFC23 and EFCSAME for the two external connectors XF and XR agree in all of them, so with checking of
*> EC-EXTERNAL-FILE-MISMATCH on the CALL has no exception, and both programs work on the one connector: EFCSAME's READ of XF
*> goes on where EFC23's stopped, and its READ of XR takes the record of the key that EFC23 set.
*> Entries that differ in one compilation group may be refused when they are translated, so none are here.
*> Fails if entries that agree are reported as a mismatch, or if EFCSAME has a connector of its own (its READ of XF is of a
*> file that is not open, or gives ONE again).
>>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EFC23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL XF ASSIGN TO "efc23.dat" ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL.
    SELECT XR ASSIGN TO "efc23r.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
DATA DIVISION.
FILE SECTION.
FD XF IS EXTERNAL.
01 XF-REC PIC X(4).
FD XR IS EXTERNAL.
01 XR-REC PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 99 IS EXTERNAL.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT XF
    MOVE "ONE" TO XF-REC WRITE XF-REC
    MOVE "TWO" TO XF-REC WRITE XF-REC
    CLOSE XF
    OPEN OUTPUT XR
    MOVE 1 TO RK MOVE "R1" TO XR-REC WRITE XR-REC
    MOVE 2 TO RK MOVE "R2" TO XR-REC WRITE XR-REC
    MOVE 3 TO RK MOVE "R3" TO XR-REC WRITE XR-REC
    CLOSE XR
    OPEN INPUT XF XR
    READ XF AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "CALLER " XF-REC
    MOVE 3 TO RK
    CALL "EFCSAME"
        ON EXCEPTION DISPLAY "EXCEPTION " FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "RETURNED"
    END-CALL
    DISPLAY "CALLER " XF-REC XR-REC
    CLOSE XF XR
    STOP RUN.
END PROGRAM EFC23.
IDENTIFICATION DIVISION.
PROGRAM-ID. EFCSAME.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL XF ASSIGN TO "efc23.dat" ORGANIZATION IS SEQUENTIAL ACCESS MODE IS SEQUENTIAL.
    SELECT XR ASSIGN TO "efc23r.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK.
DATA DIVISION.
FILE SECTION.
FD XF IS EXTERNAL.
01 XF-REC PIC X(4).
FD XR IS EXTERNAL.
01 XR-REC PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 99 IS EXTERNAL.
PROCEDURE DIVISION.
    READ XF AT END DISPLAY "NO RECORD" END-READ
    READ XR INVALID KEY DISPLAY "NO KEY" END-READ
    DISPLAY "CALLED " XF-REC XR-REC
    GOBACK.
END PROGRAM EFCSAME.
