      *>--- conformance-case
      *> id: pb6714-enter-as-computer-name-85
      *> rules: [1985-SR-VI.4.3.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6714 - ENTER is a reserved word (§1985:III.2), so it is no computer-name (§1985:VI.4.3.3 SR1:
      *> "Computer-name is a system-name."). The refusal names the word at the computer-name slot (COBOL7654),
      *> not a stray COBOL0001 at the period after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6714EN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ENTER.
       PROCEDURE DIVISION.
       P0.
           STOP RUN.
