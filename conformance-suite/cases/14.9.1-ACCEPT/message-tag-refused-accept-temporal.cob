      *>--- conformance-case
      *> id: message-tag-refused-accept-temporal
      *> rules: [SR-14.9.1.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-accept-message-tag-legal
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.3 SR3: "Identifier-2 shall not reference a data
      *> item of class alphabetic, boolean, index, message-tag, object,
      *> or pointer." MT is a data item of class message-tag. Fails if
      *> the marked line is accepted in silence.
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
<<         ACCEPT MT FROM DATE YYYYMMDD.
       END PROGRAM S14ATS.
