*>--- conformance-case
*> id: returning-group-length-differs
*> rules: [SR-14.8.3.2-p1, 2014-SR-14.8.2.1-p1, 2002-SR-14.7.2.1-p1, GR-14.8.1-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "§2023:14.8.1: the rules for returning items apply at compile time"}
*> control: suite14_returning_group_and_elementary
*> source-format: free
*>---
*> §2023:14.8.3.2 (§2014:14.8.2.1, §2002:14.7.2.1): if either operand is an alphanumeric group item, the other is
*> one or an elementary item of category alphanumeric, "and the receiving operand shall be of the same length as
*> the sending operand."
*> The receiving item is a group of 3 characters and the returning item of the called program is PIC X(2). The
*> program that has the statement is not called: the rules for "parameters and returning items apply at compile time
*> when an explicit reference is made to them from a syntax rule" (§2023:14.8.1). Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. RGLDM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM RGLDM.
IDENTIFICATION DIVISION.
PROGRAM-ID. RGLDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A.
   05 A1 PIC X(3).
PROCEDURE DIVISION.
P1.
    CALL "RGLDS" AS NESTED RETURNING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RGLDS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(2).
PROCEDURE DIVISION RETURNING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM RGLDS.
END PROGRAM RGLDC.
