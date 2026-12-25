      *>--- conformance-case
      *> id: pseudo-text-delimiter-on-two-lines-control
      *> rules: [SR-6.3.5-p6, 2014-SR-7.2.1.3-p2, 2014-SR-6.3.4-p7,
      *>    2002-SR-6.2.4-p7, 2002-SR-7.1.1.3-p2, SR-7.2.2.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pseudo-text-delimiter-on-two-lines:
      *> each delimiter stands on one line. The control marks a line of
      *> a literal continued by the fixed continuation indicator, which
      *> the test uses too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSEUDOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==XX1== BY ==ABC==
               =="Q                                                     
<<    -    "Z"== BY =="Q"==.
       01 XX1 PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ABC.
           STOP RUN.
