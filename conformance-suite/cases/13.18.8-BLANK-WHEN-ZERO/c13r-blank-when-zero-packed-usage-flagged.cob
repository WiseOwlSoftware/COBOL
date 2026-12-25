      *>--- conformance-case
      *> id: c13r-blank-when-zero-packed-usage-flagged
      *> rules: [2002-SR-13.16.8.2-2, 2014-SR-13.18.8.2-2,
      *>     SR-13.18.8.3-2, 1985-SR-VI.5.4.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-blank-when-zero-clause-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.3 SR2 "The subject of the entry shall be
      *> implicitly or explicitly described as usage display or usage
      *> national."
      *> U has usage packed-decimal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RBZ04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 G1 PIC 9(3).
       01  X PIC 9(3) BLANK WHEN ZERO.
<<     01  U PIC 9(3) USAGE PACKED-DECIMAL BLANK WHEN ZERO.
       01  H USAGE DISPLAY.
           05 H1 PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
