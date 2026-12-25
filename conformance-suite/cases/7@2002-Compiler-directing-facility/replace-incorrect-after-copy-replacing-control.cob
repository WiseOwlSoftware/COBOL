      *>--- conformance-case
      *> id: replace-incorrect-after-copy-replacing-control
      *> rules: [2002-SR-7.1-p3, 2014-SR-7.2-p3, SR-7.2.1-p3]
      *> accept: {from: 2002}
      *> files: [RPLWORD.cpy]
      *> source-format: fixed
      *>---
      *> The control of replace-incorrect-after-copy-replacing: the
      *> same program without the violation. The REPLACE statement is
      *> correct after the replacement and acts on the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLCPYK.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY RPLWORD REPLACING ==LINK== BY ==BY==.
           DISPLAY "OLD".
           STOP RUN.
