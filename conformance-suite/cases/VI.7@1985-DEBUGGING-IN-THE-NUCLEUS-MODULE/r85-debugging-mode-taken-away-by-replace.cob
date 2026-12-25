      *>--- conformance-case
      *> id: r85-debugging-mode-taken-away-by-replace
      *> rules: [1985-GR-VI.7.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.7.2: "The presence or absence of the WITH DEBUGGING
      *> MODE clause is logically determined after all COPY and REPLACE
      *> statements are processed."
      *> The REPLACE statement takes the clause away ("Pseudo-text-2 may
      *> contain zero, one, or more text words", §1985:XII.3.3 SR4), so
      *> "all debugging lines are compiled as if they were comment
      *> lines" and only START and END are shown.
       REPLACE ==WITH DEBUGGING MODE== BY ====.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85DBRA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUGGING LINE".
           DISPLAY "END".
           STOP RUN.
