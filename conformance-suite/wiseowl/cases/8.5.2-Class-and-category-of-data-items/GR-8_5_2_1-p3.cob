      *>--- conformance-case
      *> id: GR-8_5_2_1-p3
      *> rules: [GR-8.5.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1. A group with a USAGE BINARY item is used as alphanumeric by the
      *> group verbs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(3) VALUE "ABC".
          05 N PIC 9(4) BINARY VALUE 0.
       01 H USAGE BINARY.
          05 M PIC 9(4) VALUE 0.
       01 R PIC X(20) VALUE SPACES.
       01 S PIC X(20) VALUE SPACES.
       PROCEDURE DIVISION.
           STRING G DELIMITED BY SIZE INTO R
           DISPLAY "[" R(1:3) "]"
           STRING H DELIMITED BY SIZE "XY" DELIMITED BY SIZE INTO S
           DISPLAY "H STRUNG"
           STOP RUN.
