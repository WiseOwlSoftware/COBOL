*>--- conformance-case
*> id: boolean-literals-of-admitted-characters
*> rules: [SR-8.3.3.4.3-2, 2014-SR-8.3.1.2.3.2-2, 2002-SR-8.3.1.2.3.2-2, SR-8.3.3.4.3-3, 2014-SR-8.3.1.2.3.2-3,
*>    2002-SR-8.3.1.2.3.2-3, 2014-GR-8.3.1.2.3.3-1, 2002-GR-8.3.1.2.3.3-1, 2002-FMT-8.3.1.2.3.1,
*>    GR-8.3.3.4.4-1, GR-8.3.3.4.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of boolean-literal-with-the-character-2 and hexadecimal-boolean-literal-with-the-letter-g: the first literal
*> has the characters 0 and 1, and the second the hexadecimal digit 6, which is 0110.
*> A hexadecimal digit may be a small letter: BX"a" is 1010, as BX"A" is.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8BC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 1(4).
01 H PIC 1(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"0110" TO F.
    MOVE BX"6" TO H.
    IF F = H DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
    MOVE BX"a" TO H.
    IF H = B"1010" DISPLAY "SMALL LETTER" ELSE DISPLAY "ANOTHER DIGIT".
    STOP RUN.
