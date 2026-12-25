*>--- conformance-case
*> id: hexadecimal-boolean-literal-with-the-letter-g
*> rules: [SR-8.3.3.4.3-3, 2014-SR-8.3.1.2.3.2-3, 2002-SR-8.3.1.2.3.2-3, SR-8.3.3.1-p3, 2002-SR-8.3.1.2-p3,
*>    2014-SR-8.3.1.2-p3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: boolean-literals-of-admitted-characters
*> source-format: free
*>---
*> §2023:8.3.3.4.3 SR3, §2014:8.3.1.2.3.2 SR3, §2002:8.3.1.2.3.2 SR3: "Hexadecimal-digit-1 shall be a hexadecimal digit."
*> The marked statement has the hexadecimal-boolean literal BX"G".
*> Fails if the literal is accepted, whatever value the letter is given.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8BG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 1(4).
01 H PIC 1(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"0110" TO F.
    MOVE BX"G" TO H. *> <<
    IF F = H DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
    STOP RUN.
