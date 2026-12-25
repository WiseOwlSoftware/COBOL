      *>--- conformance-case
      *> id: copy-within-a-copy-statement
      *> rules: [SR-7.2.3.3-1, 2014-SR-7.2.2.2-1, 2002-SR-7.1.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: copy-within-a-copy-statement-control
      *> files: [CPWHOLE.cpy, CPWORD.cpy, CPINNER.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR1: "a COPY statement shall not appear within a
      *> COPY statement." On the marked line one stands in the REPLACING
      *> phrase of another.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY CPWHOLE REPLACING ==AA== BY ==BB== COPY CPINNER.
       01 OWN PIC X.
       COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           DISPLAY CC-X
           STOP RUN.
