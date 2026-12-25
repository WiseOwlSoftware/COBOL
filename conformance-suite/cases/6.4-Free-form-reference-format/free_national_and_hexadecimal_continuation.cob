*>--- conformance-case
*> id: free_national_and_hexadecimal_continuation
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.4.2 (§2014:6.4.1, §2002:6.3.1): a national and a hexadecimal-alphanumeric literal, each with content on both
*> of its lines, are the joined literals.
*> The control of free-national-continuation-line-without-content and free-hexadecimal-continued-line-without-content.
*> Fails if a continuation line is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRNATHEX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N(4) VALUE N"AB"-
    "CD".
01 H PIC X(2) VALUE X"41"-
    "42".
PROCEDURE DIVISION.
MAIN-P.
    IF N = N"ABCD" DISPLAY "NATIONAL" END-IF
    IF H = X"4142" DISPLAY "HEXADECIMAL" END-IF
    STOP RUN.
