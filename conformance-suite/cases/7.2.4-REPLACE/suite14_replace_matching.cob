      *>--- conformance-case
      *> id: suite14_replace_matching
      *> rules: [GR-7.2.4.4-8, 2014-GR-7.2.3.3-8, 2002-GR-7.1.3.3-8,
      *>    2002-SR-7.1.3.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:7.2.3.3 GR8c.1: "Each occurrence of a separator comma,
      *> semicolon, or space in pseudo-text-1 or in the source text is
      *> considered to be a single space."
      *> The separator comma of the operand matches a space and a
      *> separator semicolon, hexadecimal digits match in either case,
      *> and FF and GG match across a comment line. CC becomes EE, and
      *> the EE that results is not compared again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W39CC22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EE PIC X(5) VALUE "once ".
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==AA, BB== BY =="comma "==
               ==X"4a4B"== BY =="hex "==
               ==FF GG== BY =="words "==
               ==CC== BY ==EE==
               ==EE== BY =="twice"==.
           DISPLAY AA BB.
           DISPLAY AA; BB x'4A4b' FF
       *> a comment line between two words that match together
                   GG CC.
           STOP RUN.
