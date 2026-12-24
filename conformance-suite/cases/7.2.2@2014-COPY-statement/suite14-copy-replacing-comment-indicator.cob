      *>--- conformance-case
      *> id: suite14-copy-replacing-comment-indicator
      *> rules: [2014-SR-7.2.2.2-10, 2002-SR-7.1.2.2-10]
      *> files: [W14WRD.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR10: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, or the
      *> comment indicator."
      *> Word-1 is the comment indicator, which makes the rest of the
      *> line a comment, so the phrase has no operand there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WMTI0XL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14WRD REPLACING WA BY WB
               *> BY DISPLAY.
           STOP RUN.
