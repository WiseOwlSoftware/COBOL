*>--- conformance-case
*> id: returning-sign-on-the-sender-alone
*> rules: [SR-14.8.3.3-p2, 2014-SR-14.8.2.2-p2, 2002-SR-14.7.2.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: SR-14_8_3_3-p2-5-ok
*> source-format: free
*>---
*> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2): the receiving operand "shall have the same" SIGN clause as
*> a sending operand that is not an object reference. Here the returning item of the called program has the clause
*> and the receiving item has it not; in SR-14_8_3_3-p2-5 the receiving item alone has it.
*> Fails if the marked line is accepted in silence: only the clauses of the receiving item are looked for in the
*> sending one, or SIGN is left out of that direction.
IDENTIFICATION DIVISION.
PROGRAM-ID. M30SGNM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC S9(4).
PROCEDURE DIVISION.
M-P.
    CALL "M30SGNS" AS NESTED RETURNING W *> <<
    DISPLAY "DONE"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. M30SGNS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC S9(4) SIGN LEADING.
PROCEDURE DIVISION RETURNING L.
P1.
    GOBACK.
END PROGRAM M30SGNS.
END PROGRAM M30SGNM.
