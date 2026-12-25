*>--- conformance-case
*> id: subtract_giving_composite_without_receiver
*> rules: [2002-SR-14.8.40.2-1, 2014-SR-14.9.40.2-1, SR-14.9.44.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.44.3 SR1 b) (§2014:14.9.40.2 SR1, §2002:14.8.40.2 SR1): in format 2 the composite of operands is
*> determined by using all of the operands excluding what follows the word GIVING. When native arithmetic is in
*> effect, the composite of operands "shall not contain more than 31 digits" (§2023:14.7.7 SR2, §2014:14.7.6,
*> §2002:14.6.6). The control of subtract-giving-composite-before-giving: the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. SGCWRM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM SGCWRM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SGCWRS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(20) VALUE 1.
01 B PIC V9(12) VALUE .5.
01 B2 PIC V9(11) VALUE .5.
01 C PIC 9(9) VALUE 1.
01 R PIC 9(9).
PROCEDURE DIVISION.
P1.
    SUBTRACT B FROM C GIVING A. *> <<
    GOBACK.
END PROGRAM SGCWRS.
