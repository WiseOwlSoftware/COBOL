*>--- conformance-case
*> id: add-composite-of-all-operands
*> rules: [2002-SR-14.8.2.2-1, 2014-SR-14.9.2.2-1, SR-14.9.2.3-1,
*>    2002-SR-14.6.6-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: add_composite_of_31_digits
*> source-format: free
*>---
*> §2023:14.9.2.3 SR1 a) (§2014:14.9.2.2 SR1, §2002:14.8.2.2 SR1): in format 1 the composite of operands is
*> determined "by using all of the operands in the statement". When native arithmetic is in effect, the composite
*> of operands "shall not contain more than 31 digits" (§2023:14.7.7 SR2, §2014:14.7.6, §2002:14.6.6). A has 20
*> integer digits and B 12 decimal digits: 32 digits. Each is the second of its list: with the first sending operand
*> alone the composite has 21 digits, with the first receiving operand alone 20. The program that has the statement
*> is not called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACO3DM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ACO3DM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACO3DS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(20) VALUE 1.
01 B PIC V9(12) VALUE .5.
01 B2 PIC V9(11) VALUE .5.
01 C PIC 9(9) VALUE 1.
01 R PIC 9(9).
PROCEDURE DIVISION.
P1.
    ADD C A TO R B ON SIZE ERROR CONTINUE END-ADD. *> <<
    GOBACK.
END PROGRAM ACO3DS.
