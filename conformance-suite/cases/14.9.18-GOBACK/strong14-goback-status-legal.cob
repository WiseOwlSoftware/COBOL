      *>--- conformance-case
      *> id: strong14-goback-status-legal
      *> rules: [SR-14.9.18.3-6, SR-14.9.18.3-7, SR-14.9.18.3-8]
      *> accept: {from: 2023}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR6: "Identifier-2 shall reference an integer
      *> data item or a data item with usage display or usage
      *> national." SR7: "If literal-1 is numeric, it shall be an
      *> integer." SR8: "Literal-1 shall not be a zero-length literal."
      *> The STATUS phrase names an integer item that is not of usage
      *> display, items of usage display and of usage national, an
      *> integer and not (XDF, of usage display, is numeric and no
      *> integer), an integer literal, and a literal that is not
      *> zero-length. The program that has the statements is not
      *> called. The control of the flagged tests. Fails if any of them
      *> is refused.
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
       01 XDF PIC 9V9 VALUE 1.
       01 XD PIC X VALUE "1".
       01 XN PIC N VALUE N"1".
       01 XNI PIC 9 USAGE NATIONAL VALUE 1.
       PROCEDURE DIVISION.
       P1.
           GOBACK WITH ERROR STATUS XI.
       P2.
           GOBACK WITH ERROR STATUS 16.
       P3.
           GOBACK WITH ERROR STATUS "A".
       P4.
           GOBACK WITH ERROR STATUS XD.
       P5.
           GOBACK WITH ERROR STATUS XN.
       P6.
           GOBACK WITH ERROR STATUS XNI.
       P7.
           GOBACK WITH ERROR STATUS XDF.
       END PROGRAM S14GSS.
