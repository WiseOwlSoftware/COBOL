      *>--- conformance-case
      *> id: pb7683-debugging-line-continues-literal-mode
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.1.2.1-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7683 - under WITH DEBUGGING MODE a debugging line
      *> stands where the continuation line of a floating-continued
      *> literal belongs. §2002:6.4 GR5 creates a new free-form line
      *> for it, "a floating debugging indicator, followed by a space,
      *> followed by the content of the fixed-form program-text area",
      *> so it does not continue the literal. The error is at the
      *> debugging line, and the STOP RUN line, which is no continuation
      *> line, has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7683B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
      D    "DEF"
           STOP RUN.
