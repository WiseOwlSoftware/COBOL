*>--- conformance-case
*> id: GR-12_4_6_4_4-4
*> rules: [GR-12.4.6.4.4-4, 2014-GR-12.4.6.3-3, FMT-12.4.6.4.2,
*>    2014-SR-12.4.6.2-8, SR-12.4.6.4.3-8]
*> accept: {from: 2014}
*> requires: [A.3-34]
*> source-format: free
*>---
*> §2023:12.4.6.4.4 GR4, and §2014:12.4.6.3 GR3 in the same words but for the name of the format: "A sort-merge-area
*> format SAME clause specifies that memory is shared as follows: a) Any storage area allocated for the sorting or
*> merging of a sort or merge file specified in a sort-merge-area format SAME clause is available for reuse in sorting or
*> merging any of the other sort or merge files specified in that sort-merge-area format SAME clause. ... c) Storage
*> areas assigned to files specified in a sort-merge-area format SAME clause other than sort or merge files do not
*> share the same storage area with each other."
*> c: F1 and F2 are open together and each keeps the record that was moved to its area while the other's is filled and
*> written. a: SD1 is sorted, SD2 after it in the area that the first used, and SD1 once more; each gives
*> back its own records in its own order. b: what may be allocated from the areas of F1 and F2 is the implementor's; the
*> files are closed during the SORT statements and hold their records afterwards.
*> Fails if F1 and F2 share their record areas, or if a SORT finds records of the other sort file or damages the
*> files F1 and F2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAMESRT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SD1 ASSIGN TO "SD1WK".
    SELECT SD2 ASSIGN TO "SD2WK".
    SELECT F1 ASSIGN TO "F1DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT F2 ASSIGN TO "F2DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME SORT AREA FOR SD1 SD2 F1 F2.
DATA DIVISION.
FILE SECTION.
SD SD1.
01 S1-REC.
    05 S1-KEY PIC 9.
    05 S1-TXT PIC X.
SD SD2.
01 S2-REC.
    05 S2-KEY PIC 9.
    05 S2-TXT PIC X(3).
FD F1.
01 F1-REC PIC X(4).
FD F2.
01 F2-REC PIC X(4).
WORKING-STORAGE SECTION.
01 WS-EOF PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1 F2
    MOVE "AAAA" TO F1-REC
    MOVE "BBBB" TO F2-REC
    DISPLAY "F1 " F1-REC " F2 " F2-REC
    WRITE F2-REC
    DISPLAY "F1 " F1-REC
    WRITE F1-REC
    CLOSE F1 F2
    PERFORM SORT-1
    SORT SD2 ON DESCENDING KEY S2-KEY INPUT PROCEDURE IS REL2 OUTPUT PROCEDURE IS RET2
    PERFORM SORT-1
    OPEN INPUT F1 F2
    READ F1 AT END MOVE "????" TO F1-REC END-READ
    READ F2 AT END MOVE "????" TO F2-REC END-READ
    DISPLAY "F1 " F1-REC " F2 " F2-REC
    CLOSE F1 F2
    STOP RUN.
SORT-1.
    SORT SD1 ON ASCENDING KEY S1-KEY INPUT PROCEDURE IS REL1 OUTPUT PROCEDURE IS RET1.
REL1.
    MOVE "3C" TO S1-REC
    RELEASE S1-REC
    MOVE "1A" TO S1-REC
    RELEASE S1-REC
    MOVE "2B" TO S1-REC
    RELEASE S1-REC.
RET1.
    MOVE "N" TO WS-EOF
    PERFORM UNTIL WS-EOF = "Y"
        RETURN SD1
            AT END MOVE "Y" TO WS-EOF
            NOT AT END DISPLAY "SD1 " S1-REC
        END-RETURN
    END-PERFORM.
REL2.
    MOVE "2TWO" TO S2-REC
    RELEASE S2-REC
    MOVE "1ONE" TO S2-REC
    RELEASE S2-REC
    MOVE "3THR" TO S2-REC
    RELEASE S2-REC.
RET2.
    MOVE "N" TO WS-EOF
    PERFORM UNTIL WS-EOF = "Y"
        RETURN SD2
            AT END MOVE "Y" TO WS-EOF
            NOT AT END DISPLAY "SD2 " S2-REC
        END-RETURN
    END-PERFORM.
