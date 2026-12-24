*>--- conformance-case
*> id: boolean-literal-with-the-character-2
*> rules: [SR-8.3.3.4.3-2, 2014-SR-8.3.1.2.3.2-2, 2002-SR-8.3.1.2.3.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: boolean-literals-of-admitted-characters
*> source-format: free
*>---
*> §2023:8.3.3.4.3 SR2, §2014:8.3.1.2.3.2 SR2, §2002:8.3.1.2.3.2 SR2: "Boolean-character-1 shall be a boolean character, '0'
*> or '1', from the computer's coded character set."
*> The marked statement has the boolean literal B"0120", whose third character is 2.
*> Fails if the literal is accepted, whatever value the character is given.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8BF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 1(4).
01 H PIC 1(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"0120" TO F. *> <<
    MOVE BX"6" TO H.
    IF F = H DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
    STOP RUN.
