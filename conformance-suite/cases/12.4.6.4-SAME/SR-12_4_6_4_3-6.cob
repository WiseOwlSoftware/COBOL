*>--- conformance-case
*> id: SR-12_4_6_4_3-6
*> rules: [SR-12.4.6.4.3-6]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.4.3 SR6: "A given file-name that represents a sort or merge file may be specified in one record-area
*> format SAME clause and in one sort-merge-area SAME clause, and shall not be specified in a file-area format SAME
*> clause."
*> The sort files SD1 and SD2 are in one clause of each of the two allowed formats, and both are sorted. The refused
*> side is shown by the flag tests pb1087-same-sort-file-two-record-areas and pb1087-same-sort-file-file-area.
*> Fails if a sort file is refused in one of the two formats or in both together, or if a record is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAMESRT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SD1 ASSIGN TO "SD1WK".
    SELECT SD2 ASSIGN TO "SD2WK".
I-O-CONTROL.
    SAME RECORD AREA FOR SD1 SD2
    SAME SORT AREA FOR SD1 SD2.
DATA DIVISION.
FILE SECTION.
SD SD1.
01 S1-REC.
    05 S1-KEY PIC 9(3).
SD SD2.
01 S2-REC.
    05 S2-KEY PIC 9(3).
WORKING-STORAGE SECTION.
01 EOF-FLAG PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-PARA.
    SORT SD1 ON DESCENDING KEY S1-KEY INPUT PROCEDURE IS IN-1 OUTPUT PROCEDURE IS OUT-1
    SORT SD2 ON ASCENDING KEY S2-KEY INPUT PROCEDURE IS IN-2 OUTPUT PROCEDURE IS OUT-2
    STOP RUN.
IN-1.
    MOVE 111 TO S1-KEY
    RELEASE S1-REC
    MOVE 333 TO S1-KEY
    RELEASE S1-REC
    MOVE 222 TO S1-KEY
    RELEASE S1-REC.
IN-2.
    MOVE 666 TO S2-KEY
    RELEASE S2-REC
    MOVE 444 TO S2-KEY
    RELEASE S2-REC
    MOVE 555 TO S2-KEY
    RELEASE S2-REC.
OUT-1.
    MOVE "N" TO EOF-FLAG
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SD1 AT END MOVE "Y" TO EOF-FLAG NOT AT END DISPLAY "SD1 " S1-REC END-RETURN
    END-PERFORM.
OUT-2.
    MOVE "N" TO EOF-FLAG
    PERFORM UNTIL EOF-FLAG = "Y"
        RETURN SD2 AT END MOVE "Y" TO EOF-FLAG NOT AT END DISPLAY "SD2 " S2-REC END-RETURN
    END-PERFORM.
