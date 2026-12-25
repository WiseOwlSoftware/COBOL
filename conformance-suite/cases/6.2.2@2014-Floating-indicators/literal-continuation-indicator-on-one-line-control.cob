      *>--- conformance-case
      *> id: literal-continuation-indicator-on-one-line-control
      *> rules: [2014-SR-6.2.2.1-3, 2014-SR-6.3.4-p7, 2002-SR-6.1.2.1-3,
      *>    2002-SR-6.2.4-p7, SR-6.2.3.2-3, SR-6.3.5-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-6_2_2_1-3-2: the two characters of the
      *> literal continuation indicator stand on one line. The control
      *> marks a line that the fixed continuation indicator joins to the
      *> line before it, which is obsolete at 2023, as the continued
      *> line of the test is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPL3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AB"-
           "CD".
           MOVE "E                                                      
<<    -    "F" TO X.
           DISPLAY X.
           STOP RUN.
