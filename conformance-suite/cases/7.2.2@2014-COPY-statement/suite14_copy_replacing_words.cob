      *>--- conformance-case
      *> id: suite14_copy_replacing_words
      *> rules: [2014-SR-7.2.2.2-10, 2002-SR-7.1.2.2-10]
      *> accept: [2002, 2014]
      *> files: [W14WRD.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.2.2.2 SR10: "Word-1 or word-2 may be any single COBOL
      *> word except 'COPY', the compiler directive indicator, or the
      *> comment indicator."
      *> The REPLACING phrase has two pairs of single words. The control
      *> of the cases in which one word is of the kinds the rule
      *> excepts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WW2L3GZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WB PIC X VALUE "B".
       01 WA PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14WRD REPLACING WA BY WB
<<             SHOW BY DISPLAY.
           STOP RUN.
