      *>--- conformance-case
      *> id: g2002-copy-library-text-word-323-control
      *> rules: [2002-SR-7.1.2.2-11]
      *> accept: [2002]
      *> files: [G2CWG.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR11: "The length of a text-word within
      *> pseudo-text and within library text shall be from 1 through
      *> 322 character positions." The last word of the library text
      *> that is a literal has 322: 160 pairs of quotation symbols and
      *> its two quotation symbols. Fails if the limit for library
      *> text is lower. The control of
      *> g2002-copy-library-text-word-323.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CWG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(160).
       01 V PIC X(160).
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G2CWG.
           IF V = QUOTE DISPLAY "OK" ELSE DISPLAY "CUT" END-IF
           STOP RUN.
