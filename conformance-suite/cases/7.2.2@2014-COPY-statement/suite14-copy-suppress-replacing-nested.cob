      *>--- conformance-case
      *> id: suite14-copy-suppress-replacing-nested
      *> rules: [2014-GR-7.2.2.3-11, 2002-GR-7.1.2.3-11]
      *> flag: {kind: syntax, at: [2002, 2014], why: "A requirement on
      *>    the source text, stated among the general rules"}
      *> control: suite14_copy_suppress_nested
      *> files: [W14OUT.cpy, W14INN.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the rule is a general rule, and of a general rule
      *> that could have been a syntax rule the standard says "An
      *> implementation may, but is not required to, flag violations of
      *> such rules" (§2014:3.2.1, §2002:3.1.1).
      *> §2014:7.2.2.3 GR11: "If the REPLACING phrase is specified, the
      *> library text shall not contain a COPY statement."
      *> The COPY statement has the SUPPRESS and the REPLACING phrase,
      *> and its library text contains a COPY statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WER2BWR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OLDV PIC X VALUE "O".
       01 NEWV PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY W14OUT SUPPRESS REPLACING
               ==OLDV== BY ==NEWV==.
           STOP RUN.
