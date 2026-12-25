      *>--- conformance-case
      *> id: copy-replacing-word-on-a-debugging-line-control
      *> rules: [2002-SR-7.1.2.2-10]
      *> accept: [2002]
      *> files: [W14WRD.cpy]
      *> source-format: fixed
      *>---
      *> The control of
      *> copy-replacing-floating-debugging-indicator-by-word: word-2 is
      *> DISPLAY, and the pair is written on a debugging line, whose
      *> words take part in the COPY statement (§2002:6.2.7: a debugging
      *> line is like a comment line only "After all COPY and REPLACE
      *> statements have been processed").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDBGWRDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14WRD REPLACING WA BY WB
<<     >>D     SHOW BY DISPLAY.
           STOP RUN.
