*>--- conformance-case
*> id: free-hexadecimal-continued-line-without-content
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_national_and_hexadecimal_continuation
*> source-format: free
*>---
*> §2023:6.4.2 (§2014:6.4.1, §2002:6.3.1): "At least one alphanumeric character, national character, or
*> hexadecimal digit of the literal content shall be specified on the continued line and on each
*> continuation line." The continued line of the hexadecimal literal, the one of the entry's level-number, has no
*> hexadecimal digit.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRHEXNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N(4) VALUE N"AB"-
    "CD".
*> <<
01 H PIC X(2) VALUE X""-
    "4142".
PROCEDURE DIVISION.
MAIN-P.
    IF N = N"ABCD" DISPLAY "NATIONAL" END-IF
    IF H = X"4142" DISPLAY "HEXADECIMAL" END-IF
    STOP RUN.
