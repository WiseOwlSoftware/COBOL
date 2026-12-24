*>--- conformance-case
*> id: format_odo_table_roundtrip_2002
*> rules: [2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-9, 2002-GR-13.16.22.3-11,
*>    2014-GR-13.18.24.3-3, 2014-FMT-13.18.24.1]
*> accept: [2002, 2014]
*> constructs: [format-clause-2002]
*> requires: [A.3-23, A.4.8]
*> source-format: free
*> portable: unverified
*>---
*> ISO/IEC 1989:2002 13.16.22 FORMAT clause over a record description entry that holds a variable-occurrence table (13.16.36 OCCURS, Format 2).
*> GR3: "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
*> The elementary entries of a table are its occurrences, and 13.16.36.3 GR7 says which it has: "The value of the data item referenced by
*> data-name-1 represents the current number of occurrences of the subject of the entry." So a record written with three occurrences has
*> three occurrences formatted, one with none has none, and each comes back as it was written: GR9 "For a READ statement, each selected data
*> item is formatted as necessary to the appropriate internal representation. The record area contains the resultant logical record in internal
*> representation." and GR11 "restored to the same internal representation when read with the same FORMAT clause on the same implementation".
*> The record area is cleared between the reads, so a READ that delivered nothing, or the occurrences of an earlier record, shows; and the
*> record a READ delivers is as long as its description says for the count it holds (the DEPENDING ON item of the RECORD clause receives
*> the number of bytes of the record read), whatever the maximum is. Why it can fail: an occurrence the count does not reach restored
*> anyway (the record is longer than its description), an occurrence the count reaches left out, a binary or packed item restored with a lost
*> sign or scale, or the count restored after the table it governs.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTODO2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTODO2.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS DEPENDING ON WS-SIZE
    FORMAT CHARACTER NUMERIC DATA.
01 F-REC.
    05 F-COUNT PIC 9(2) COMP.
    05 F-TAG PIC X(3).
    05 F-ENTRY OCCURS 0 TO 4 TIMES DEPENDING ON F-COUNT.
        10 E-NAME PIC X(2).
        10 E-QTY PIC S9(4) COMP.
        10 E-PRICE PIC S9(3)V99 PACKED-DECIMAL.
        10 E-CODE PIC 9(2).
WORKING-STORAGE SECTION.
01  R-X PIC X.
01 WS-NAMES PIC X(8) VALUE "AABBCCDD".
01 WS-TAGS PIC X(9) VALUE "ONETWOTHR".
01 WS-COUNTS.
    05 WS-COUNT-OF PIC 9 OCCURS 3 TIMES.
01 I PIC 9.
01 R PIC 9.
01 WS-BAD PIC 9 VALUE 0.
01 WS-SIZE PIC 9(3) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    MOVE 3 TO WS-COUNT-OF (1).
    MOVE 0 TO WS-COUNT-OF (2).
    MOVE 4 TO WS-COUNT-OF (3).
    OPEN OUTPUT F.
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > 3
        MOVE WS-COUNT-OF (R) TO F-COUNT
        MOVE WS-TAGS (3 * R - 2:3) TO F-TAG
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > F-COUNT
            MOVE WS-NAMES (2 * I - 1:2) TO E-NAME (I)
            COMPUTE E-QTY (I) = I * 100 - 300
            COMPUTE E-PRICE (I) = I * 7.25 - 20
            COMPUTE E-CODE (I) = 10 * I + 5
        END-PERFORM
        COMPUTE WS-SIZE = FUNCTION LENGTH (F-COUNT) + FUNCTION LENGTH (F-TAG) + F-COUNT * FUNCTION LENGTH (F-ENTRY (1))
        WRITE F-REC
    END-PERFORM.
    CLOSE F.
    OPEN INPUT F.
    PERFORM VARYING R FROM 1 BY 1 UNTIL R > 3
        INITIALIZE F-REC
        READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ
        MOVE 0 TO WS-BAD
        IF F-COUNT NOT = WS-COUNT-OF (R) OR F-TAG NOT = WS-TAGS (3 * R - 2:3)
                OR WS-SIZE NOT = FUNCTION LENGTH (F-COUNT) + FUNCTION LENGTH (F-TAG) + WS-COUNT-OF (R) * FUNCTION LENGTH (F-ENTRY (1))
            MOVE 1 TO WS-BAD
        END-IF
        PERFORM VARYING I FROM 1 BY 1 UNTIL I > WS-COUNT-OF (R)
            IF E-NAME (I) NOT = WS-NAMES (2 * I - 1:2) OR E-QTY (I) NOT = I * 100 - 300
                    OR E-PRICE (I) NOT = I * 7.25 - 20 OR E-CODE (I) NOT = 10 * I + 5
                MOVE 1 TO WS-BAD
            END-IF
        END-PERFORM
        IF WS-BAD = 0
            MOVE R TO R-X
            DISPLAY "RECORD " R-X " RESTORED"
        ELSE
            MOVE R TO R-X
            DISPLAY "RECORD " R-X " WRONG"
        END-IF
    END-PERFORM.
    CLOSE F.
    STOP RUN.
