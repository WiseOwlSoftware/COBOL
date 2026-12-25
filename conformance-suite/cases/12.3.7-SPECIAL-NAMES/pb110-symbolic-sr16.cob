      *>--- conformance-case
      *> id: pb110-symbolic-sr16
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16, GR-12.3.7.4-11]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "a name without an integer is
      *>    visible in the source text"}
      *> control: pb110-symbolic-sr16-control
      *> source-format: fixed
      *>---
      *> ISO 12.3.7.3 SR16 c: "There shall be a one-to-one correspondence between occurrences of
      *> symbolic-character-1 and occurrences of integer-1" - two names against one integer is COBOL1670
      *> (kb/Work PB110; the clause was accepted-inert before it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110S16.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS S3 S4 ARE 7.
       PROCEDURE DIVISION.
           STOP RUN.
