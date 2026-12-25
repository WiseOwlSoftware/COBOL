      *>--- conformance-case
      *> id: g2023-display-directive-after-text
      *> rules: [SR-7.3.12.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: g2023-display-directive-after-text-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR1 - "The DISPLAY directive shall begin on a
      *> new line": the directive follows a statement on its line.
      *> Another rule forbids it too (§2023:7.3.3 SR2), so no program
      *> breaks this part alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPNLNB.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "X" >>DISPLAY "BBB"
           STOP RUN.
