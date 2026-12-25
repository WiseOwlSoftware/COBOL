      *>--- conformance-case
      *> id: g2002-input-output-section-in-interface
      *> rules: [SR-12.4.3-1, 2014-SR-12.4.2-1, 2002-SR-12.3.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-input-output-section-in-interface-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.3 SR1 - "The input-output section shall not be
      *> specified within an interface definition": the interface IOSIF
      *> has one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IOSIFB.
       ENVIRONMENT DIVISION.
<<     INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       END INTERFACE IOSIFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSMNB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM IOSMNB.
