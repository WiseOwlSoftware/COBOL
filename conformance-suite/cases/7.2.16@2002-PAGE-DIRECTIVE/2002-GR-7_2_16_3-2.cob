      *>--- conformance-case
      *> id: 2002-GR-7_2_16_3-2
      *> rules: [2002-FMT-7.2.16.1, 2014-FMT-7.3.17.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.16.1, the PAGE directive, in the data division and
      *> in the procedure division. It acts on the listing alone, and
      *> the values are those of the program without it. A compiler
      *> that refuses the directive fails. The later text has the same
      *> format: §2014:7.3.17.1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGEDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       >>PAGE
       01 Y PIC 9 VALUE 5.
       01 EX PIC Z.
       01 EY PIC Z.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE PAGE"
       >>PAGE
           ADD 1 TO X
           MOVE X TO EX
           MOVE Y TO EY
           DISPLAY "AFTER PAGE " EX EY
           STOP RUN.
