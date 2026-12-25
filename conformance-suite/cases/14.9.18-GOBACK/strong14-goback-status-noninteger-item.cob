      *>--- conformance-case
      *> id: strong14-goback-status-noninteger-item
      *> rules: [SR-14.9.18.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-goback-status-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR6: "Identifier-2 shall reference an integer
      *> data item or a data item with usage display or usage
      *> national." XF is not an integer data item and its usage is
      *> packed-decimal. Fails if the marked line is accepted in
      *> silence.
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
<<         GOBACK WITH ERROR STATUS XF.
       P2.
           GOBACK WITH ERROR STATUS 16.
       P3.
           GOBACK WITH ERROR STATUS "A".
       END PROGRAM S14GSS.
