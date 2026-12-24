      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p3-2
      *> rules: [2002-GR-8.5.2-p3, 2014-GR-8.5.2-p3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3, 2014-A.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p3: an alphanumeric group item is treated as
      *> though it had a usage of display, so it satisfies STRING's
      *> "usage display or national" (§2002:14.8.39.2 SR1) although
      *> its subordinate items are binary.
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
