      *>--- conformance-case
      *> id: all-literal-as-a-string-sending-operand-control
      *> rules: [SR-8.3.3.6.3-1, 2002-SR-8.3.1.2.5.2-1, 2014-SR-8.3.1.2.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> all-literal-as-a-string-sending-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRALL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED BY SIZE INTO W
           DISPLAY W
           STOP RUN.
