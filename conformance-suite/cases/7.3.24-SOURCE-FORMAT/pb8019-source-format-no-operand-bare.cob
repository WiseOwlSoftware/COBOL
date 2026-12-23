      *>--- conformance-case
      *> id: pb8019-source-format-no-operand-bare
      *> rules: [FMT-7.3.24.2, 2002-FMT-7.2.18.1,
      *>    2014-FMT-7.3.19.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The format is SOURCE FORMAT IS { FIXED | FREE }
      *> (§2023:7.3.24.2; §2014:7.3.19.1; §2002:7.2.18.1), whose braces
      *> ask for one of FIXED and FREE, both underlined: >>SOURCE
      *> writes neither and is refused, COBOL1911.
       >>SOURCE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8019E.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
