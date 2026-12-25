      *>--- conformance-case
      *> id: r85-debugging-mode-from-a-library-text
      *> rules: [1985-GR-VI.7.2-p3]
      *> accept: [85]
      *> files: [r85dbgm.cpy]
      *> source-format: fixed
      *>---
      *> §1985:VI.7.2: "The presence or absence of the WITH DEBUGGING
      *> MODE clause is logically determined after all COPY and REPLACE
      *> statements are processed."
      *> The clause is the text that the COPY statement brings into the
      *> SOURCE-COMPUTER paragraph, so the debugging line is compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBCP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER COPY R85DBGM.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUGGING LINE".
           DISPLAY "END".
           STOP RUN.
