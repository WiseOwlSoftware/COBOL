*>--- conformance-case
*> id: divide_formats_with_identifiers
*> rules: [2002-FMT-14.8.11.1, 2014-FMT-14.9.11.1, FMT-14.9.12.2, GR-14.9.12.4-1, 2014-GR-14.9.11.3-2, GR-14.9.12.4-2,
*>    2002-GR-14.8.11.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.12.2 (§2014:14.9.11.1, §2002:14.8.11.1): the five formats, INTO, INTO GIVING, BY GIVING, INTO
*> REMAINDER and BY REMAINDER. Each is written with identifiers as the operands, with several receiving operands
*> where the format admits them, and with both SIZE ERROR phrases.
*> The divisor is 4 and the dividend 18: the quotient is 4.5, which is 4 without ROUNDED and 5 with it, and the
*> remainder is 2.
*> A compiler that lacks a form does not translate the program; one that takes the operands in the other order
*> displays 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIVFWI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99 VALUE 4.
01 B PIC 99 VALUE 18.
01 B1 PIC 99 VALUE 18.
01 B2 PIC 99 VALUE 18.
01 Q1 PIC 99 VALUE 0.
01 Q2 PIC 99 VALUE 0.
01 E1 PIC Z9.
01 E2 PIC Z9.
PROCEDURE DIVISION.
M-P.
    DIVIDE A INTO B1 B2 ROUNDED
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "INTO"
    END-DIVIDE
    MOVE B1 TO Q1
    MOVE B2 TO Q2
    PERFORM SHOW
    DIVIDE A INTO B GIVING Q1 Q2 ROUNDED
        NOT ON SIZE ERROR DISPLAY "INTO GIVING"
        ON SIZE ERROR DISPLAY "SIZE ERROR"
    END-DIVIDE
    PERFORM SHOW
    DIVIDE B BY A GIVING Q1 Q2 ROUNDED
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "BY GIVING"
    END-DIVIDE
    PERFORM SHOW
    DIVIDE A INTO B GIVING Q1 ROUNDED REMAINDER Q2
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "INTO REMAINDER"
    END-DIVIDE
    PERFORM SHOW
    DIVIDE B BY A GIVING Q1 REMAINDER Q2
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "BY REMAINDER"
    END-DIVIDE
    PERFORM SHOW
    STOP RUN.
SHOW.
    MOVE Q1 TO E1
    MOVE Q2 TO E2
    DISPLAY "  " E1 " " E2
    MOVE 0 TO Q1 Q2.
