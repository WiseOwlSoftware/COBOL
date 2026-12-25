      *>--- conformance-case
      *> id: strong14-accept-message-tag-legal
      *> rules: [SR-14.9.1.3-1, SR-14.9.1.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.3 SR1: "Identifier-1 shall reference neither a
      *> strongly-typed group item nor a data item of class index,
      *> message-tag, object, or pointer." SR3: "Identifier-2 shall not
      *> reference a data item of class alphabetic, boolean, index,
      *> message-tag, object, or pointer." An elementary numeric item
      *> is the operand beside a data item of class message-tag that no
      *> statement names. The control of the flagged tests. Fails if
      *> either statement is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ATM.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPT MESSAGE-TAG"
           GOBACK.
       END PROGRAM S14ATM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ATS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(8).
       01 MT USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       P1.
           ACCEPT N.
       P2.
           ACCEPT N FROM DATE YYYYMMDD.
       END PROGRAM S14ATS.
