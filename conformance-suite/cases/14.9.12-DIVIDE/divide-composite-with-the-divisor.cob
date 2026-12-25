*>--- conformance-case
*> id: divide-composite-with-the-divisor
*> rules: [2002-SR-14.8.11.2-4, 2014-SR-14.9.11.2-4, SR-14.9.12.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: divide_composite_with_the_divisor_control
*> source-format: free
*>---
*> §2023:14.9.12.3 SR4 (§2014:14.9.11.2 SR4, §2002:14.8.11.2 SR4): the composite of operands is determined "by
*> using all of the operands in the statement excluding the data item that follows the word REMAINDER". When
*> native arithmetic is in effect, it "shall not contain more than 31 digits" (§2023:14.7.7 SR2, §2014:14.7.6,
*> §2002:14.6.6).
*> The dividend A has 20 integer digits and the divisor B 12 decimal digits: 32 digits. The dividend with the
*> quotient has 20. Fails if the divisor is not counted.
IDENTIFICATION DIVISION.
PROGRAM-ID. DCWDV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(20) VALUE 1.
01 B PIC V9(12) VALUE .5.
01 B2 PIC V9(11) VALUE .5.
01 C PIC 9(9) VALUE 1.
01 R PIC 9(9) VALUE 0.
01 E PIC ZZ9.
PROCEDURE DIVISION.
P1.
    DIVIDE B INTO A GIVING R REMAINDER C *> <<
    MOVE R TO E
    DISPLAY E
    STOP RUN.
END PROGRAM DCWDV.
