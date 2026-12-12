      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4933-options-paragraph-with-an-item-named-options
      *> rules: [FMT-11.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4933 - at COBOL-85, where 8.9 leaves OPTIONS free, a data item named OPTIONS
      *> is a user-defined word, and the OPTIONS paragraph (§2023:11.9.2), a COBOL-2002 paragraph,
      *> draws the same edition refusal COBOL0804 as without the item.
      *> The reservation gate retypes the declared free word to a user-defined word, but gives
      *> the header back its keyword where its user-word reading fails (kb/Work PB4933, PB4958).
      *> Fails if the paragraph draws COBOL1971 (not a paragraph of the IDENTIFICATION DIVISION).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4933O.
       OPTIONS.
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OPTIONS PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: l1c20-options-clause-no-period
      *> rules: [SR-11.9.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:11.9.3 SR1 — an OPTIONS paragraph clause without the
      *> terminating separator period.
      *> "1) If any of the clauses are specified, then there shall be
      *>   a terminating separator period."
      *>   OK  §2023:11.9.3 SR1  (Syntax rule)
      *> The ARITHMETIC IS NATIVE clause (a clause of every edition
      *> that has the OPTIONS paragraph, §2023:11.9.5.1) is written and no
      *> separator period follows it before the DATA DIVISION header,
      *> so SR1 is violated. This is a pure general-format rule, so the
      *> expected rejection is the parser's missing-period diagnostic
      *> COBOL0307.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20B.
       OPTIONS.
           ARITHMETIC IS NATIVE
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W.
           STOP RUN.
