      *>--- conformance-case
      *> id: 2014-SR-7_2-p3-legal
      *> rules: [2014-SR-7.2-p3]
      *> accept: [2014]
      *> files: [P3BRK.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control: the replacing action leaves the statement whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BRKL.
       PROCEDURE DIVISION.
           COPY P3BRK REPLACING ==YY== BY ==XX==.
           ZZ "OK".
           STOP RUN.
