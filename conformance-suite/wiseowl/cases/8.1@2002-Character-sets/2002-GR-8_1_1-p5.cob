*>--- conformance-case
*> id: 2002-GR-8_1_1-p5
*> rules: [2002-GR-8.1.1-p5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.1.1 p5: "an implementor may recognize a combination of characters from the computer's alphanumeric coded
*> character set and the computer's national coded character set". WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.1-34): no mixed data is recognized. Each character of an alphanumeric item is one character position,
*> whatever it is: a letter, an accented letter and a letter of another script make LENGTH 3, and no shift code is
*> looked for in X"0E" and X"0F". The row is ruled implementor-only (conformance-suite/implementor-only.json); this test
*> pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. MIXDATA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC X(3) VALUE "AéΩ".
01 WS-S PIC X(4) VALUE X"0E41420F".
01 WS-E PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION LENGTH (WS-A) TO WS-E
    DISPLAY "LENGTH" WS-E
    IF WS-A (2:1) = "é" DISPLAY "ONE POSITION" ELSE DISPLAY "OTHER" END-IF
    DISPLAY "[" WS-S (2:2) "]"
    STOP RUN.
