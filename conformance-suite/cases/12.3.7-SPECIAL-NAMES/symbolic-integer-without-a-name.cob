      *>--- conformance-case
      *> id: symbolic-integer-without-a-name
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb110-symbolic-sr16-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR16c (§2014:12.3.6.2 SR16c, §2002:12.2.6.2
      *> SR16c): "There shall be a one-to-one correspondence between
      *> occurrences of symbolic-character-1 and occurrences of
      *> integer-1."
      *> The integer 9 has no symbolic-character. pb110-symbolic-sr16
      *> has the other side, a name without an integer. A compiler that
      *> drops the integer left over accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A06SYI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         SYMBOLIC CHARACTERS S3 S4 ARE 7 8 9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
