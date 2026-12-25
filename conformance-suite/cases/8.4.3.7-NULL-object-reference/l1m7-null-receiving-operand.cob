*>--- conformance-case
*> id: l1m7-null-receiving-operand
*> rules: [SR-8.4.3.7.3-1, 2002-SR-8.4.2.7.2-1,
*>    2014-SR-8.4.2.7.2-1]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: l1m7-null-receiving-operand-control
*>---
      *> ISO §2023:8.4.3.7.3 SR1 — the predefined object reference NULL
      *> written as the RECEIVING operand of SET (object-reference
      *> format).
      *> Rule: "NULL shall not be specified as a receiving operand."
      *> cite.py: OK  §2023:8.4.3.7.3 SR1  (Syntax rules)
      *> §2023:14.9.39.3 SR8: "Identifier-3 shall be any item of class
      *> object that is permitted as a receiving item."
      *> cite.py: OK  §2023:14.9.39.3 SR8
      *> §2023:14.9.39.3 SR9: "Identifier-4 shall be an object reference;"
      *> cite.py: OK  §2023:14.9.39.3 SR9
      *> The first SET (OR1 receives NULL) is the legal direction —
      *> NULL is an object reference (§2023:8.4.3.7.3 SR2), so
      *> §2023:14.9.39.3 SR9 admits it
      *> as the sender.  The second SET reverses the operands: NULL is
      *> class object, so SR8 would accept it on class grounds, and only
      *> SR1 forbids it as a receiving operand.  Every receiving position
      *> parses NULL (kb/Work PB1551), so the receiving chokepoint
      *> refuses it by SR1 (COBOL3977); it used to be a parse error
      *> re-coded to 8.9 (COBOL0901).  Below 2002 USAGE OBJECT
      *> REFERENCE does not exist at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7NUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET OR1 TO NULL
           SET NULL TO OR1  *> <<
           STOP RUN.
       END PROGRAM L1M7NUL.
