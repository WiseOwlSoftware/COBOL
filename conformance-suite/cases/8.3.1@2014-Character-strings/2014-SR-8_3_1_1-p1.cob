      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-p1
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-8_3_1_1-p1-control
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1 (§2002:8.3.1.1): "A COBOL word is a
      *> character-string of not more than 31 characters that forms"
      *> one of six kinds of word, "a system-name" among them. The
      *> computer-name, a system-name, has 32 characters. Fails if
      *> the length is checked of user-defined words only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSN32.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. ABCDEFGHIJ-ABCDEFGHIJ-ABCDEFGHIJ.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
