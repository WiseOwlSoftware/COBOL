      *>--- conformance-case
      *> id: strong14-goback-status-noninteger-literal
      *> rules: [SR-14.9.18.3-7]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-goback-status-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR7: "If literal-1 is numeric, it shall be an
      *> integer." The literal 1.5 is numeric and not an integer. Fails
      *> if the marked line is accepted in silence.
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
<<         GOBACK WITH ERROR STATUS 1.5.
       P3.
           GOBACK WITH ERROR STATUS "A".
       END PROGRAM S14GSS.
