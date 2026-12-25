*>--- conformance-case
*> id: format_roundtrip_bit_2002
*> rules: [2002-GR-13.16.22.3-7, 2002-GR-13.16.22.3-11,
*>    2002-FMT-13.3.4.1, 2002-FMT-13.16.22.1]
*> accept: [2002, 2014]
*> constructs: [format-clause-2002]
*> requires: [A.4.8]
*> source-format: free
*>---
*> A record with two usage bit items, which share a byte (8.5.1.6.3), and an item of another class is written and read with the
*> clause FORMAT BIT. §2023:13.18.24.4 GR11: "Data items selected for formatting are restored to the same internal representation when
*> read with the same FORMAT clause", and GR7: an item not selected "is transferred as is". Which items BIT selects (GR5) is not shown:
*> the representation on the medium may be the internal one (GR10). §2014:13.18.24.3 and §2002:13.16.22.3 have the same rules. Fails if a bit
*> is shifted into its neighbour's place, or if the character item is lost.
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
    STOP RUN.
