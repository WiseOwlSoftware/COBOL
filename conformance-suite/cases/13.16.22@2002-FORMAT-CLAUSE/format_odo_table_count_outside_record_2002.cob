*>--- conformance-case
*> id: format_odo_table_count_outside_record_2002
*> rules: [2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-9]
*> accept: [2002, 2014]
*> constructs: [format-clause-2002]
*> requires: [A.4.8]
*> source-format: free
*>---
*> ISO/IEC 1989:2002 13.16.22 FORMAT clause over a record description entry whose variable-occurrence table depends on a data item that is not in
*> the record (13.16.36.2 SR18 lets it lie outside: it shall not occupy a byte position between the table and the end of the record
*> description entry). GR3: "Elementary data description entries of the selected record description entry are used to determine the data items
*> to be formatted." The occurrences of the table are those 13.16.36.3 GR7 gives: "The value of the data item referenced by data-name-1
*> represents the current number of occurrences of the subject of the entry", and GR9 makes the program set that item "to the number of
*> occurrences to be written before the execution of any RELEASE, REWRITE, or WRITE statement referencing that record description entry".
*> GR7 also governs the READ: the description used to format the record read, and the references after it, holds the occurrences the count item
*> holds then (13.16.36.3 GR8a), so each READ is made with the count item set to the count the record was written with, and the record comes
*> back with those occurrences, in a record as long as its description says for them (the DEPENDING ON item of the RECORD clause receives the
*> number of bytes of the record read). Why it can fail: an occurrence left out, the record length wrong, or a binary item restored with a lost
*> sign.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTODO3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTODO3.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS DEPENDING ON WS-SIZE
    FORMAT CHARACTER NUMERIC DATA.
01 F-REC.
    05 F-TAG PIC X(3).
    05 F-ITEM PIC S9(4) COMP OCCURS 0 TO 5 TIMES DEPENDING ON WS-N.
WORKING-STORAGE SECTION.
01 WS-TAGS PIC X(6) VALUE "ABCXYZ".
01 WS-COUNTS.
    05 WS-COUNT-OF PIC 9 OCCURS 2 TIMES.
01 WS-N PIC 9.
01 WS-SIZE PIC 9(3) VALUE 0.
01 I PIC 9.
01 R PIC 9.
01 RX REDEFINES R PIC X.
01 WS-BAD PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN.
    MOVE 3 TO WS-COUNT-OF (1).
    MOVE 1 TO WS-COUNT-OF (2).
    OPEN OUTPUT F.
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > 2
        MOVE WS-COUNT-OF (R) TO WS-N
        MOVE WS-TAGS (3 * R - 2:3) TO F-TAG
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > WS-N
            COMPUTE F-ITEM (I) = I * 11 - 20
        END-PERFORM
        COMPUTE WS-SIZE = FUNCTION LENGTH (F-TAG) + WS-N * FUNCTION LENGTH (F-ITEM (1))
        WRITE F-REC
    END-PERFORM.
    CLOSE F.
    OPEN INPUT F.
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > 2
        MOVE WS-COUNT-OF (R) TO WS-N
        INITIALIZE F-REC
        READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ
        MOVE 0 TO WS-BAD
        IF F-TAG NOT = WS-TAGS (3 * R - 2:3)
                OR WS-SIZE NOT = FUNCTION LENGTH (F-TAG) + WS-COUNT-OF (R) * FUNCTION LENGTH (F-ITEM (1))
            MOVE 1 TO WS-BAD
        END-IF
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > WS-COUNT-OF (R)
            IF F-ITEM (I) NOT = I * 11 - 20 MOVE 1 TO WS-BAD END-IF
        END-PERFORM
        IF WS-BAD = 0
            DISPLAY "RECORD " RX " RESTORED"
        ELSE
            DISPLAY "RECORD " RX " WRONG"
        END-IF
    END-PERFORM.
    CLOSE F.
    STOP RUN.
