*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: format_roundtrip_character_numeric_2002
*> rules: [2002-GR-13.16.22.3-1, 2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-4, 2002-GR-13.16.22.3-6, 2002-GR-13.16.22.3-7, 2002-GR-13.16.22.3-8, 2002-GR-13.16.22.3-9, 2002-GR-13.16.22.3-11]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.24 (ISO/IEC 1989:2002 13.16.22) FORMAT clause. Records written to the file are formatted to an external
*> representation and converted back on input: "For a READ statement, each selected data item is formatted as necessary to the appropriate
*> internal representation. The record area contains the resultant logical record in internal representation." (GR9) and "Data items selected
*> for formatting are restored to the same internal representation when read with the same FORMAT clause on the same implementation" (GR11).
*> CHARACTER selects the alphanumeric and display numeric items (GR4), NUMERIC the binary and packed ones (GR6), and a data item no kind selects
*> is transferred as is (GR7). The representation on the medium is the implementor's (GR10), so the test asks only what a program can see:
*> that every item of both records is back, negative values and the largest values included. Why it can fail: an item formatted but not
*> restored, a sign lost, a scale lost, or a value too wide for the formatted text.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTR02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTR02.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
01 F-REC.
    05 F-TEXT   PIC X(6).
    05 F-ZONED  PIC S9(4).
    05 F-UNSIGN PIC 9(3).
    05 F-BIN    PIC S9(4) COMP.
    05 F-PACK   PIC S9(5)V99 COMP-3.
WORKING-STORAGE SECTION.
01 WS-COUNT PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "ALPHA" TO F-TEXT.
    MOVE -12 TO F-ZONED.
    MOVE 7 TO F-UNSIGN.
    MOVE -300 TO F-BIN.
    MOVE -1234.56 TO F-PACK.
    WRITE F-REC.
    MOVE "BETA" TO F-TEXT.
    MOVE 9999 TO F-ZONED.
    MOVE 999 TO F-UNSIGN.
    MOVE 9999 TO F-BIN.
    MOVE 99999.99 TO F-PACK.
    WRITE F-REC.
    CLOSE F.
    OPEN INPUT F.
    PERFORM 2 TIMES
        ADD 1 TO WS-COUNT
        INITIALIZE F-REC
        READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ
        EVALUATE WS-COUNT
            WHEN 1
                IF F-TEXT = "ALPHA" AND F-ZONED = -12 AND F-UNSIGN = 7
                        AND F-BIN = -300 AND F-PACK = -1234.56
                    DISPLAY "RECORD 1 RESTORED"
                ELSE
                    DISPLAY "RECORD 1 WRONG"
                END-IF
            WHEN 2
                IF F-TEXT = "BETA" AND F-ZONED = 9999 AND F-UNSIGN = 999
                        AND F-BIN = 9999 AND F-PACK = 99999.99
                    DISPLAY "RECORD 2 RESTORED"
                ELSE
                    DISPLAY "RECORD 2 WRONG"
                END-IF
        END-EVALUATE
    END-PERFORM.
    CLOSE F.
    GOBACK.
END PROGRAM FMTR02.
*>--- test
*> id: format_odo_table_count_outside_record_2002
*> rules: [2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-9]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> ISO/IEC 1989:2002 13.16.22 FORMAT clause over a record description entry whose variable-occurrence table depends on a data item that is not in
*> the record (13.16.36.2 SR18 lets it lie outside: it shall not occupy a byte position between the table and the end of the record
*> description entry). GR3: "Elementary data description entries of the selected record description entry are used to determine the data items
*> to be formatted." The occurrences of the table are those 13.16.36.3 GR7 gives: "The value of the data item referenced by data-name-1
*> represents the current number of occurrences of the subject of the entry", and GR9 makes the program set that item "to the number of
*> occurrences to be written before the execution of any RELEASE, REWRITE, or WRITE statement referencing that record description entry".
*> A record read carries its occurrences on the medium, so each READ is made with the count item holding zero, and the record still comes back
*> with the occurrences it was written with, in a record as long as its description says for them (the DEPENDING ON item of the RECORD clause
*> receives the number of bytes of the record read). Why it can fail: the count item consulted by the READ, an occurrence left out or one the
*> count does not reach restored anyway (the record is longer than its description), or a binary item restored with a lost sign.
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
    05 F-ITEM PIC S9(4) COMP OCCURS 1 TO 5 TIMES DEPENDING ON WS-N.
WORKING-STORAGE SECTION.
01 WS-TAGS PIC X(6) VALUE "ABCXYZ".
01 WS-COUNTS.
    05 WS-COUNT-OF PIC 9 OCCURS 2 TIMES.
01 WS-N PIC 9.
01 WS-SIZE PIC 9(3) VALUE 0.
01 I PIC 9.
01 R PIC 9.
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
        MOVE 0 TO WS-N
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
            DISPLAY "RECORD " R " RESTORED"
        ELSE
            DISPLAY "RECORD " R " WRONG"
        END-IF
    END-PERFORM.
    CLOSE F.
    GOBACK.
END PROGRAM FMTODO3.
*>--- test
*> id: format_odo_table_roundtrip_2002
*> rules: [2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-9, 2002-GR-13.16.22.3-11]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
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
        10 E-PRICE PIC S9(3)V99 COMP-3.
        10 E-CODE PIC 9(2).
WORKING-STORAGE SECTION.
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
            DISPLAY "RECORD " R " RESTORED"
        ELSE
            DISPLAY "RECORD " R " WRONG"
        END-IF
    END-PERFORM.
    CLOSE F.
    GOBACK.
END PROGRAM FMTODO2.
*>--- test
*> id: format_roundtrip_bit_2002
*> rules: [2002-GR-13.16.22.3-5]
*> accept: [2002]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.24.4 GR5 (ISO/IEC 1989:2002 13.16.22.3 GR5): "If BIT is specified, data items described with class boolean and usage bit
*> are selected for formatting." Two usage bit items share a byte (8.5.1.6.3); both come back with their bits, and the data item of another class
*> beside them is transferred as is (GR7). Why it can fail: a bit shifted into its neighbour's place, or the character item lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTB02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTB02.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT BIT DATA.
01 F-REC.
    05 F-FLAGS-1 PIC 1(3) USAGE BIT.
    05 F-FLAGS-2 PIC 1(4) USAGE BIT.
    05 F-NAME    PIC X(2).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE B"101" TO F-FLAGS-1.
    MOVE B"0110" TO F-FLAGS-2.
    MOVE "OK" TO F-NAME.
    WRITE F-REC.
    CLOSE F.
    OPEN INPUT F.
    INITIALIZE F-REC.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF F-FLAGS-1 = B"101" AND F-FLAGS-2 = B"0110" AND F-NAME = "OK"
        DISPLAY "BITS RESTORED"
    ELSE
        DISPLAY "BITS WRONG"
    END-IF.
    CLOSE F.
    GOBACK.
END PROGRAM FMTB02.
