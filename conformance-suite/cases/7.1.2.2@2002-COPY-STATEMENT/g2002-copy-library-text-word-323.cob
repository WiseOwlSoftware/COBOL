      *>--- conformance-case
      *> id: g2002-copy-library-text-word-323
      *> rules: [2002-SR-7.1.2.2-11]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-copy-library-text-word-323-control
      *> files: [G2CWB.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR11 - "The length of a text-word within
      *> pseudo-text and within library text shall be from 1
      *> through 322 character positions": the national literal of
      *> the library text is a text-word of 323: N, 160 pairs of
      *> quotation symbols, which are the 160 characters that a
      *> literal can have, and its two quotation symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CWB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(160).
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G2CWB.
           DISPLAY "OK"
           STOP RUN.
