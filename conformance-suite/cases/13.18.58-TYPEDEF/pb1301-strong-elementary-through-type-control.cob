      *>--- conformance-case
      *> id: pb1301-strong-elementary-through-type-control
      *> rules: [SR-13.18.58.3-1, 2014-SR-13.18.58.2-1,
      *>    2002-SR-13.16.56.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1301-strong-elementary-through-type: the same
      *> program without the STRONG phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52STRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E TYPEDEF PIC X(3).
       01 T TYPEDEF TYPE E.
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
