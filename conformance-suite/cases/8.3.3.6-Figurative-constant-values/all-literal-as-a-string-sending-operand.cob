      *>--- conformance-case
      *> id: all-literal-as-a-string-sending-operand
      *> rules: [SR-8.3.3.6.3-1, 2002-SR-8.3.1.2.5.2-1, 2014-SR-8.3.1.2.5.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: all-literal-as-a-string-sending-operand-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
<<         STRING ALL "AB" DELIMITED BY SIZE INTO W
           DISPLAY W
           STOP RUN.
