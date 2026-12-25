*>--- conformance-case
*> id: divide_composite_without_remainder
*> rules: [2002-SR-14.8.11.2-4, 2014-SR-14.9.11.2-4, SR-14.9.12.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.12.3 SR4 (§2014:14.9.11.2 SR4, §2002:14.8.11.2 SR4): the composite of operands is determined "by
*> using all of the operands in the statement excluding the data item that follows the word REMAINDER". When
*> native arithmetic is in effect, the composite of operands "shall not contain more than 31 digits"
*> (§2023:14.7.7 SR2, §2014:14.7.6, §2002:14.6.6). The control of divide-composite-with-the-quotient: the same
*> program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. DCWRM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM DCWRM.
IDENTIFICATION DIVISION.
PROGRAM-ID. DCWRS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(20) VALUE 1.
01 B PIC V9(12) VALUE .5.
01 B2 PIC V9(11) VALUE .5.
01 C PIC 9(9) VALUE 1.
01 R PIC 9(9).
PROCEDURE DIVISION.
P1.
    DIVIDE C INTO A GIVING R REMAINDER B ON SIZE ERROR CONTINUE END-DIVIDE. *> <<
    GOBACK.
END PROGRAM DCWRS.
