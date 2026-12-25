      *>--- conformance-case
      *> id: suite14-replace-the-word-copy-control
      *> rules: [GR-7.2.2.5-p1, 2014-GR-7.2.1.4-p1, 2002-GR-7.1.1.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite14-replace-the-word-copy: pseudo-text-1
      *> holds the word SHOW, a text-word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1M0JO2C.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==SHOW== BY ==DISPLAY==.
           DISPLAY "A".
           STOP RUN.
