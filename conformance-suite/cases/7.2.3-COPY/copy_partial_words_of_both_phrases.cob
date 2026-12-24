      *>--- conformance-case
      *> id: copy_partial_words_of_both_phrases
      *> rules: [SR-7.2.3.3-13, 2014-SR-7.2.2.2-15, 2002-SR-7.1.2.2-16]
      *> accept: {from: 2002}
      *> files: [CPBOTH.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR13, §2014:7.2.2.2 SR15 and §2002:7.1.2.2 SR16
      *> allow no literal as a partial word. Here each partial word is a
      *> COBOL word, with LEADING and with TRAILING. The control of the
      *> tests 2014-SR-7_2_2_2-15 and -2 to -5.
      *> Fails if one of the phrases is refused, if BB-X is not defined,
      *> or if TRAILING acts outside the library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPBOTHP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPBOTH REPLACING LEADING ==AA== BY ==BB==
                             TRAILING ==CC== BY ==DD==.
       01 BB-CC PIC X(3) VALUE "own".
       PROCEDURE DIVISION.
           DISPLAY BB-X
           DISPLAY BB-CC
           STOP RUN.
