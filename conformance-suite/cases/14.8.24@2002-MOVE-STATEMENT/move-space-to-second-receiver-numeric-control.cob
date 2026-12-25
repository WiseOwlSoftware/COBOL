      *>--- conformance-case
      *> id: move-space-to-second-receiver-numeric-control
      *> rules: [2002-SR-14.8.24.2-5, 2014-SR-14.9.24.2-5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of move-space-to-second-receiver-numeric: the same
      *> program with another figurative constant, which is moved to the
      *> numeric item too. That move is an archaic element of both
      *> editions (§2002:G.1 item 2; §2014:F.1 item 2), and what a
      *> compiler reports of it is no report of SPACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  X PIC X(4).
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ALL "1" TO X N.
           DISPLAY R.
           STOP RUN.
