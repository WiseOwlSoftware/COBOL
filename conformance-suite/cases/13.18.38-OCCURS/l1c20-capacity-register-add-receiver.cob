      *>--- conformance-case
      *> id: l1c20-capacity-register-add-receiver
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15,
      *>    2014-SR-13.18.38.2-32, 2014-GR-13.18.38.3-15]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the capacity item
      *>    is written as the receiving operand of an ADD statement"}
      *> control: l1c20-capacity-register-add-receiver-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.38.3 SR32 and 13.18.38.4 GR15: the
      *> capacity item data-name-3 used as an arithmetic resultant.
      *> "32) Data-name-3 shall not be referenced as a receiving item,
      *>   except as the operand of a variable-table format SET
      *>   statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> "Data-name-3 shall not be referenced as a receiving operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> ADD 1 TO T-CAP names T-CAP as the ADD receiving item (its
      *> resultant identifier).
      *> The statement is not a SET statement, so the exception does
      *> not apply and the source shall be rejected.
      *> Fails if the rule is checked in the MOVE statement alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
<<         ADD 1 TO T-CAP.
           STOP RUN.
