*>--- conformance-case
*> id: pb416-initialize-target-constant-record
*> rules: [SR-13.18.15.3-2, SR-14.9.20.3-7, 2014-GR-8.6.3-p13,
*>    2014-SR-14.9.19.2-6, GR-8.6.4-p13, 2014-SR-13.18.15.2-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB416 — ISO 14.9.20.3 SR7: "The data item referenced by identifier-1 is the receiving operand."
*> That is not a designation, it is a CONSEQUENCE: identifier-1 is thereby subject to every receiving-operand
*> prohibition the standard states, and 13.18.15.3 SR2 is one — "Neither the data item described by the
*> subject of the entry nor any data item subordinate to the subject of the entry shall be specified as a
*> receiving data item."
*> The CONSTANT RECORD clause is COBOL-2014 (13.18.15; VCR row 7.48), so 85 and 2002 are not reject editions for this
*> program — below 2014 it is refused for the clause itself (COBOL0900), which is a different rule.
*> Before PB416, INITIALIZE resolved identifier-1 with the plain reference resolver instead of the ONE
*> receiving chokepoint, so COBOL1548 — the diagnostic the MOVE form of the same store already got — never
*> fired and the structured constant was DESTROYED at run time, silently. identifier-1 now resolves through
*> ExpressionBinder.ResolveReceiving, which is a funnel rather than a check: the CAPACITY register, a
*> constant-name, LINE-COUNTER and PAGE-COUNTER are refused by the same routing, and so is the next
*> receiving-operand prohibition added there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CN PIC 9(4) VALUE 7.
          05 CA PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE CR.
           STOP RUN.
