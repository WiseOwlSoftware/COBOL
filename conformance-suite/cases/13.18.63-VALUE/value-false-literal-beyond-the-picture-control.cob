      *>--- conformance-case
      *> id: value-false-literal-beyond-the-picture-control
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of value-false-literal-beyond-the-picture: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 5.
           88  W-FIVE VALUE 5 WHEN SET TO FALSE 12.
       PROCEDURE DIVISION.
       MAIN-P.
           SET W-FIVE TO FALSE
           IF W = 12
               DISPLAY "W IS 12"
           END-IF
           STOP RUN.
