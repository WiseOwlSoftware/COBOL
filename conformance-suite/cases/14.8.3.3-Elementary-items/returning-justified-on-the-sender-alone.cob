*>--- conformance-case
*> id: returning-justified-on-the-sender-alone
*> rules: [SR-14.8.3.3-p2, 2014-SR-14.8.2.2-p2, 2002-SR-14.7.2.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: SR-14_8_3_3-p2-4-ok
*> source-format: free
*>---
*> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2): the receiving operand "shall have the same" JUSTIFIED clause as
*> a sending operand that is not an object reference. Here the returning item of the called program has the clause
*> and the receiving item has it not; in SR-14_8_3_3-p2-4 the receiving item alone has it.
*> A compiler that only looks for the clauses of the receiving item in the sending one accepts the marked line.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26JSM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(4).
PROCEDURE DIVISION.
M-P.
    CALL "A26JSS" AS NESTED RETURNING W *> <<
    DISPLAY "DONE"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26JSS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4) JUSTIFIED RIGHT.
PROCEDURE DIVISION RETURNING L.
P1.
    MOVE "A" TO L
    GOBACK.
END PROGRAM A26JSS.
END PROGRAM A26JSM.
