      *>--- conformance-case
      *> id: archaic-2002-copy-replacing-word-control
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [OBSLIB.cpy]
      *> source-format: fixed
      *>---
      *> The control of archaic-2002-copy-replacing-word: the program
      *> without the archaic element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<         COPY OBSLIB.
       01  W-D PIC X VALUE "6".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-B W-D.
           STOP RUN.
