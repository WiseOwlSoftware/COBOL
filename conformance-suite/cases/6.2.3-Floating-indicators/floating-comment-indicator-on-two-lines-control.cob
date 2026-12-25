      *>--- conformance-case
      *> id: floating-comment-indicator-on-two-lines-control
      *> rules: [SR-6.2.3.2-3, 2014-SR-6.2.2.1-3, 2002-SR-6.1.2.1-3,
      *>    SR-6.3.5-p6, 2014-SR-6.3.4-p7, 2002-SR-6.2.4-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of floating-comment-indicator-on-two-lines:
      *> the indicator stands on one line. The control marks a line of a
      *> literal continued by the fixed continuation indicator, which is
      *> obsolete at 2023 as the word continued in the test is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTCMTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X *> COMMENT
           MOVE "DEF                                                    
<<    -    "Z" TO X *> COMMENT
           DISPLAY X
           STOP RUN.
