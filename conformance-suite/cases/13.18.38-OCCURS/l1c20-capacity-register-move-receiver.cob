      *>--- conformance-case
      *> id: l1c20-capacity-register-move-receiver
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15,
      *>    2014-SR-13.18.38.2-32, 2014-GR-13.18.38.3-15]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the capacity
      *>    data-name is the receiving operand of the MOVE statement,
      *>    which the source text shows"}
      *> control: c13d-occurs-capacity-received-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.38.3 SR32 / §2023:13.18.38.4 GR15 — the CAPACITY
      *> register data-name-3 used as a MOVE receiving operand.
      *> "32) Data-name-3 shall not be referenced as a receiving item,
      *>   except as the operand of a variable-table format SET
      *>   statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> "15) ... Data-name-3 shall not be referenced as a receiving
      *>   operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> MOVE 4 TO T-CAP names T-CAP as the MOVE receiving item.
      *> The statement is not a SET statement, so the exception does
      *> not apply and the source shall be rejected: COBOL1523,
      *> whose meaning is exactly this violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
<<         MOVE 4 TO T-CAP.
           STOP RUN.
