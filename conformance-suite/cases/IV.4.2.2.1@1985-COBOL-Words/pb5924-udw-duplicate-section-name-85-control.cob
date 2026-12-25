      *>--- conformance-case
      *> id: pb5924-udw-duplicate-section-name-85-control
      *> rules: [1985-SR-IV.4.2.2.1.1-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-udw-duplicate-section-name-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWDSN-C.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM DUP-SEC.
           STOP RUN.
       DUP-SEC SECTION.
       P1.
           DISPLAY "A".
       DUP-SEC-2 SECTION.
       P2.
           DISPLAY "B".
