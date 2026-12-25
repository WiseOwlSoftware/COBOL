*>--- conformance-case
*> id: call-nested-returning-shorter-item
*> rules: [2002-SR-14.8.4.2-22, 2014-SR-14.9.4.2-25, SR-14.9.4.3-25]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: call_nested_returning_same_length
*> source-format: free
*>---
*> §2023:14.9.4.3 SR25: "The rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning items
*> apply" (§2014:14.9.4.2 SR25, §2002:14.8.4.2 SR22). §2023:14.8.3.2: opposite an alphanumeric group item "the
*> receiving operand shall be of the same length as the sending operand". The group that CNRNS returns has four
*> characters and S three. The program that has the statement is not called. Fails if the marked line is accepted
*> in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNRSLM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM CNRSLM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNRSLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(3).
01 F PIC X(4).
PROCEDURE DIVISION.
P1.
    CALL "CNRNS" AS NESTED RETURNING S. *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNRNS.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 L1 PIC X(4).
PROCEDURE DIVISION RETURNING L.
P2.
    MOVE "RET4" TO L
    GOBACK.
END PROGRAM CNRNS.
END PROGRAM CNRSLS.
