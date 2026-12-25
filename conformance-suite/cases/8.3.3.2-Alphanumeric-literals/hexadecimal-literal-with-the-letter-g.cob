*>--- conformance-case
*> id: hexadecimal-literal-with-the-letter-g
*> rules: [SR-8.3.3.1-p3, 2002-SR-8.3.1.2-p3, 2014-SR-8.3.1.2-p3,
*>    SR-8.3.3.2.3-5, 2014-SR-8.3.1.2.1.2-5, 2002-SR-8.3.1.2.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: hexadecimal_literal_of_digits_control
*> source-format: free
*>---
*> §2023:8.3.3.1: "The hexadecimal digits are the basic digits '0' through '9'
*> and the basic letters 'A' through 'F'", and §2023:8.3.3.2.3 SR5:
*> "Hex-character-sequence-1 shall be composed of hexadecimal digits." G is none,
*> however many digits a character has.
IDENTIFICATION DIVISION.
PROGRAM-ID. HEXLETG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(8) VALUE ALL "Z".
PROCEDURE DIVISION.
MAIN-P.
    IF A = X"4G4F4E4F" *> <<
        DISPLAY "EQUAL"
    ELSE
        DISPLAY "NOT EQUAL"
    END-IF
    STOP RUN.
