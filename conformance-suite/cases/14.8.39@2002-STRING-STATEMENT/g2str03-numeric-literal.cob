      *>--- conformance-case
      *> id: g2str03-numeric-literal
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1, 1985-SR-VI.6.25.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g2str03-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.39.2 SR1: "All literals shall be described as
      *> alphanumeric, boolean, or national literals" (§1985:VI.6.25.3
      *> SR2: "All literals must be described as nonnumeric literals").
      *> The first literal of the marked statement is alphanumeric, the
      *> second numeric. Fails if only the first is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R               PIC X(6) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING "A" 12 DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
