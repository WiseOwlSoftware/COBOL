      *>--- conformance-case
      *> id: 2014-SR-11_10_2-6-legal
      *> rules: [2014-SR-11.10.2-6, 2002-SR-11.9.2-6, SR-11.10.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_10_2-6: the outermost program has no
      *> INITIAL clause, so the RECURSIVE clause of the program two
      *> levels down is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IOUT.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IMID.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19ILEAF IS RECURSIVE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19ILEAF.
       END PROGRAM S19IMID.
       END PROGRAM S19IOUT.
