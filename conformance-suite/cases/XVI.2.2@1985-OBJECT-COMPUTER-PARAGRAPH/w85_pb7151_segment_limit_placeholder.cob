      *>--- conformance-case
      *> id: w85_pb7151_segment_limit_placeholder
      *> rules: [1985-SR-XVI.2.2.3-1]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002, segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.2.3 SR1: the Segmentation module's OBJECT-COMPUTER
      *> computer-name is a system-name; the placeholder computer-name
      *> with SEGMENT-LIMIT, and a fixed and an independent segment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 5.
       MAIN-PARA.
           PERFORM OVL-PARA.
           DISPLAY "BACK IN 5".
           STOP RUN.
       OVL-SEC SECTION 60.
       OVL-PARA.
           DISPLAY "INDEPENDENT 60".
