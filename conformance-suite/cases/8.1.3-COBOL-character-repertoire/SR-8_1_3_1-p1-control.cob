      *>--- conformance-case
      *> id: SR-8_1_3_1-p1-control
      *> rules: [SR-8.1.3.1-p1, 2002-SR-8.1.2-p1, 2014-SR-8.1.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.1.3.1 p1. Control of SR-8_1_3_1-p1; displays A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R813C.
       PROCEDURE DIVISION.
       MAIN-P.
      *> line 8 follows
           DISPLAY X"41".
           STOP RUN.
