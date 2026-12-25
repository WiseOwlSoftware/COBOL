      *>--- conformance-case
      *> id: copy-replacing-floating-debugging-indicator-by-word
      *> rules: [2002-SR-7.1.2.2-10]
      *> flag: {kind: syntax, at: [2002]}
      *> control: copy-replacing-word-on-a-debugging-line-control
      *> files: [W14WRD.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR10: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, the
      *> floating debug indicator, or the comment indicator." Word-2 is
      *> the floating debugging indicator. The marked line is itself a
      *> debugging line, as in the control, so a warning for that
      *> obsolete element is drawn at both.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDBGWRD.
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
<<     >>D     SHOW BY >>D.
           STOP RUN.
