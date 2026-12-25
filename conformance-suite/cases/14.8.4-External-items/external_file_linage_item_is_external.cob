*>--- conformance-case
*> id: external_file_linage_item_is_external
*> rules: [GR-14.8.4.2-p1]
*> accept: {from: 2023}
*> requires: [A.4.11, A.3-46, A.3-37]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall
*> be external data items and shall refer to the same corresponding storage in each runtime element for which the
*> file connector is used."
*> The LINAGE item is one external data item: the program is called. external-linage-externality-at-2023 has an
*> item that is not external.
*> A compiler that refuses an external file with a LINAGE item displays the name of a condition.
>>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EFLEM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "efle.dat".
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL
    LINAGE IS EFLEL LINES.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 EFLEL PIC 99 EXTERNAL.
01 EXC PIC X(31).
PROCEDURE DIVISION.
M-P.
    CALL "EFLES"
        ON EXCEPTION
            MOVE FUNCTION EXCEPTION-STATUS TO EXC
            DISPLAY EXC
        NOT ON EXCEPTION
            DISPLAY "CALLED"
    END-CALL
    STOP RUN.
END PROGRAM EFLEM.
IDENTIFICATION DIVISION.
PROGRAM-ID. EFLES.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "efle.dat".
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL
    LINAGE IS EFLEL LINES.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 EFLEL PIC 99 EXTERNAL.
PROCEDURE DIVISION.
P1.
    DISPLAY "IN THE CALLED PROGRAM"
    GOBACK.
END PROGRAM EFLES.
