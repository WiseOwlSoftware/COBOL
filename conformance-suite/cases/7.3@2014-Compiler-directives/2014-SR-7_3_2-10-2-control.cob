      *>--- conformance-case
      *> id: 2014-SR-7_3_2-10-2-control
      *> rules: [2014-SR-7.3.2-10, 2002-SR-7.2.2-10, SR-7.3.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-7_3_2-10-2: both literals are plain ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALLK.
       PROCEDURE DIVISION.
       >>IF "A" = "A"
           DISPLAY "X"
       >>END-IF
           STOP RUN.
