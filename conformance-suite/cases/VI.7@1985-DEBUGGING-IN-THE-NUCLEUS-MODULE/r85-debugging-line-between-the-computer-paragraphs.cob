      *>--- conformance-case
      *> id: r85-debugging-line-between-the-computer-paragraphs
      *> rules: [1985-SR-VI.7.3-p5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-debugging-line-before-object-computer-control
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph." The marked line stands after the
      *> SOURCE-COMPUTER paragraph and holds the OBJECT-COMPUTER
      *> paragraph itself, so it is not after that paragraph.
      *> Without that line the program is a correct one too. In the
      *> control the paragraph is in a line that is no debugging
      *> line. Fails if debugging lines are allowed after the
      *> SOURCE-COMPUTER paragraph, as in COBOL 2002 (§2002:6.2.7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133DBGF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
<<    DOBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RUN".
      D    DISPLAY "DEBUGGING LINE".
           STOP RUN.
