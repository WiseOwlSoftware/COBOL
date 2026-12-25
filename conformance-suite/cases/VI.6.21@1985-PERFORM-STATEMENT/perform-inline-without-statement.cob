      *>--- conformance-case
      *> id: perform-inline-without-statement
      *> rules: [1985-SR-VI.6.21.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-inline-without-statement-control
      *>---
      *> The leg of §1985:VI.6.21.3 SR1: no procedure-name-1 and no
      *> imperative-statement-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFNOI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 X PIC X VALUE "1".
       01 F PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM 2 TIMES END-PERFORM.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
