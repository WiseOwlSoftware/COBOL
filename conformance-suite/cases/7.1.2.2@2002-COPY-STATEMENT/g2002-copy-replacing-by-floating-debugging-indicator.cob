      *>--- conformance-case
      *> id: g2002-copy-replacing-by-floating-debugging-indicator
      *> rules: [2002-SR-7.1.2.2-10]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-copy-replacing-by-floating-debugging-indicator-control
      *> files: [W02WRD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR10 - "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, the
      *> floating debug indicator, or the comment indicator": word-2 is
      *> the floating debugging indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQ9CY9MB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W02WRD REPLACING WA BY WB
<<             SHOW BY >>D.
           STOP RUN.
