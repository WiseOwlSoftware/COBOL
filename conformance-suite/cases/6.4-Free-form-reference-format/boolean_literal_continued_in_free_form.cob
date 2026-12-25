*>--- conformance-case
*> id: boolean_literal_continued_in_free_form
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2, 2002-SR-6.3.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.4.2 p2: "Alphanumeric literals, boolean literals, and national literals may be continued
*> across lines." The two parts make B"10100101".
*> A compiler that loses the second part has 10100000 in B and displays the second line.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLFREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(8) VALUE B"1010"-
    "0101".
PROCEDURE DIVISION.
MAIN-P.
    IF B = B"10100101" DISPLAY "JOINED".
    IF B = B"10100000" DISPLAY "FIRST PART ALONE".
    STOP RUN.
