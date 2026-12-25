      *>--- conformance-case
      *> id: suite14-copy-replacing-copy-by-word
      *> rules: [2014-SR-7.2.2.2-10, 2002-SR-7.1.2.2-10,
      *>    1985-SR-XII.2.3-6]
      *> flag: {kind: syntax, at: [85, 2002, 2014]}
      *> control: suite14_copy_replacing_words
      *> files: [W14WRD.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR10: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, or the
      *> comment indicator."
      *> Word-2 is COPY. Word-1 of its pair, NOWHERE, is no word of the
      *> library text, so nothing is replaced by it and the library text
      *> is that of the control: the pair alone is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WT01HCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14WRD REPLACING WA BY WB
               SHOW BY DISPLAY
<<             NOWHERE BY COPY.
           STOP RUN.
