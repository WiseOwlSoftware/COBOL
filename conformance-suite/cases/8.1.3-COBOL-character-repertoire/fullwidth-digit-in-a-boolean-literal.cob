*>--- conformance-case
*> id: fullwidth-digit-in-a-boolean-literal
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: digits_in_a_boolean_literal
*> source-format: free
*>---
*> §2023:8.1.3.1 p1, §2014:8.1.2 p1, §2002:8.1.2 p1: "COBOL words, separators, picture symbols, numeric literals, the currency sign, floating
*> format indicator characters, and the content of boolean and hexadecimal literals are defined in the COBOL character repertoire."
*> The content of the boolean literal on the marked line ends in the fullwidth digit zero, FF10, which is no character of the
*> repertoire: the boolean characters are the basic digits 0 and 1.
*> Fails if a compiler takes it for the digit 0, or drops it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24BOOF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(2) USAGE DISPLAY.
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"1０" TO B  *> <<
    IF B = B"10" DISPLAY "10" END-IF
    STOP RUN.
