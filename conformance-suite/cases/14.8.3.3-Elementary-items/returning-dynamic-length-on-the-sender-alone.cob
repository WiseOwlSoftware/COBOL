*>--- conformance-case
*> id: returning-dynamic-length-on-the-sender-alone
*> rules: [SR-14.8.3.3-p2, 2014-SR-14.8.2.2-p2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: SR-14_8_3_3-p2-3-ok
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:14.8.3.3 (§2014:14.8.2.2): the receiving operand "shall have the same" DYNAMIC LENGTH clause as
*> a sending operand that is not an object reference. Here the returning item of the called program has the clause
*> and the receiving item has it not; in SR-14_8_3_3-p2-3 the receiving item alone has it.
*> Fails if the marked line is accepted in silence: only the clauses of the receiving item are looked for in the
*> sending one, or DYNAMIC LENGTH is left out of that direction.
IDENTIFICATION DIVISION.
PROGRAM-ID. M30DYNM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X.
PROCEDURE DIVISION.
M-P.
    CALL "M30DYNS" AS NESTED RETURNING W *> <<
    DISPLAY "DONE"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. M30DYNS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION RETURNING L.
P1.
    GOBACK.
END PROGRAM M30DYNS.
END PROGRAM M30DYNM.
