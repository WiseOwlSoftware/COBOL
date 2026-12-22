      *>--- conformance-case
      *> id: SR-6_3_7_3-1-control
      *> rules: [SR-6.3.7.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.7.3 p1. Control of SR-6_3_7_3-1: the inline comment follows
      *> the second part of the continued literal; displays ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR63731C.
       PROCEDURE DIVISION.
           DISPLAY "AB"-
               "CD". *> comment
           STOP RUN.
