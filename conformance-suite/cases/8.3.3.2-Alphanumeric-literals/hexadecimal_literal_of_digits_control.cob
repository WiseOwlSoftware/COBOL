*>--- conformance-case
*> id: hexadecimal_literal_of_digits_control
*> rules: [SR-8.3.3.1-p3, 2002-SR-8.3.1.2-p3, 2014-SR-8.3.1.2-p3,
*>    SR-8.3.3.2.3-5, 2014-SR-8.3.1.2.1.2-5, 2002-SR-8.3.1.2.1.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.3.1: "The hexadecimal digits are the basic digits '0' through '9'
*> and the basic letters 'A' through 'F'." The control of
*> hexadecimal-literal-with-the-letter-g. The item holds eight letters Z, and
*> the literal has fewer characters than eight.
IDENTIFICATION DIVISION.
PROGRAM-ID. HEXLETG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(8) VALUE ALL "Z".
PROCEDURE DIVISION.
MAIN-P.
    IF A = X"4E4F4E4F"
        DISPLAY "EQUAL"
    ELSE
        DISPLAY "NOT EQUAL"
    END-IF
    STOP RUN.
