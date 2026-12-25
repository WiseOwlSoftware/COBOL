      *>--- conformance-case
      *> id: picture-symbols-mutually-exclusive-control
      *> rules: [2002-SR-13.16.38.2-13, 2002-SR-13.16.38.2-16,
      *>    2002-SR-13.16.38.2-17, 2002-SR-13.16.38.2-19,
      *>    2014-SR-13.18.40.2-14, 2014-SR-13.18.40.2-17,
      *>    2014-SR-13.18.40.2-18, 2014-SR-13.18.40.2-20,
      *>    SR-13.18.40.3-17, SR-13.18.40.3-20, SR-13.18.40.3-21,
      *>    SR-13.18.40.3-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the tests of picture symbols that exclude each
      *> other in one character-string (§2023:13.18.40.3 SR17, SR20,
      *> SR21, SR23): the same program, whose character-string has the
      *> symbols '9' and '.' alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEXCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
