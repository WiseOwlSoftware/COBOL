*>--- conformance-case
*> id: external_file_status_items_by_their_storage
*> rules: [GR-14.8.4.2-p1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.8.4.2: for each external file connector the file status data items "shall be external data items and shall refer to
*> the same corresponding storage in each runtime element for which the file connector is used."
*> The file status item of the main program is ST, the first item of the external record XSTREC. In XSTORA, ST is the second
*> item of that record, so it is other storage: the CALL statement takes the ON EXCEPTION phrase with
*> EC-EXTERNAL-DATA-MISMATCH (§2023:14.9.4.4 GR3). In XSTORB, ST is the first item again and the program runs, although
*> the name of the second item is another one. The records have the same number of bytes, as §2023:13.18.22.4 GR6 asks.
*> Fails if a compiler compares the names of the items, or of their records, and not their place: XSTORA runs.
>>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. XSTORM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "xstor.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 XSTREC EXTERNAL.
   05 ST PIC XX.
   05 OTHER-ST PIC XX.
01 EXC PIC X(31).
PROCEDURE DIVISION.
MAIN-P.
    CALL "XSTORA"
        ON EXCEPTION PERFORM SHOW-NAME
        NOT ON EXCEPTION DISPLAY "CALLED"
    END-CALL
    CALL "XSTORB"
        ON EXCEPTION PERFORM SHOW-NAME
        NOT ON EXCEPTION DISPLAY "CALLED"
    END-CALL
    STOP RUN.
SHOW-NAME.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY EXC.
END PROGRAM XSTORM.
IDENTIFICATION DIVISION.
PROGRAM-ID. XSTORA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "xstor.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 XSTREC EXTERNAL.
   05 OTHER-ST PIC XX.
   05 ST PIC XX.
PROCEDURE DIVISION.
P1.
    DISPLAY "IN XSTORA"
    GOBACK.
END PROGRAM XSTORA.
IDENTIFICATION DIVISION.
PROGRAM-ID. XSTORB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "xstor.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 XSTREC EXTERNAL.
   05 ST PIC XX.
   05 SPARE PIC XX.
PROCEDURE DIVISION.
P1.
    DISPLAY "IN XSTORB"
    GOBACK.
END PROGRAM XSTORB.
