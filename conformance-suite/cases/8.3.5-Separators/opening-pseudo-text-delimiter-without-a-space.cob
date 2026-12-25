      *>--- conformance-case
      *> id: opening-pseudo-text-delimiter-without-a-space
      *> rules: [2002-SR-8.3.2-8, 2014-SR-8.3.2-8, SR-8.3.5-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: opening-pseudo-text-delimiter-without-a-space-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.2 SR8: "The separator space may optionally
      *> immediately precede all separators except: ... c) The opening
      *> pseudo-text delimiter, where the preceding space is required."
      *> No space stands before the opening delimiter of the marked line
      *> that follows BY.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSPOPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==XX1== BY==AAA==.
           DISPLAY XX1.
           STOP RUN.
