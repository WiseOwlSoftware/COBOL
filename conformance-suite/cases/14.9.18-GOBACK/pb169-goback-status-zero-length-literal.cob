      *>--- conformance-case
      *> id: pb169-goback-status-zero-length-literal
      *> rules: [SR-14.9.18.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-goback-status-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR8: "Literal-1 shall not be a zero-length
      *> literal." The literal is zero-length. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GSM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK WITH STATUS"
           GOBACK.
       END PROGRAM S14GSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XI PIC 9 PACKED-DECIMAL VALUE 1.
       01 XF PIC 9V9 PACKED-DECIMAL VALUE 1.
       PROCEDURE DIVISION.
       P1.
           GOBACK WITH ERROR STATUS XI.
       P2.
           GOBACK WITH ERROR STATUS 16.
       P3.
<<         GOBACK WITH ERROR STATUS "".
       END PROGRAM S14GSS.
