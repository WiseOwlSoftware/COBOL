      *>--- conformance-case
      *> id: g2002-copy-replacing-by-floating-debugging-indicator-control
      *> rules: [2002-SR-7.1.2.2-10]
      *> accept: [2002]
      *> files: [W02WRD.cpy]
      *> source-format: fixed
      *>---
      *> The control of g2002-copy-replacing-by-floating-debugging-indicator:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQ9CY9MBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W02WRD REPLACING WA BY WB
<<             SHOW BY DISPLAY.
           STOP RUN.
