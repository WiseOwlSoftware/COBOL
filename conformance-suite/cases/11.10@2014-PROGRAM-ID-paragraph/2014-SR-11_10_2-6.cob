      *>--- conformance-case
      *> id: 2014-SR-11_10_2-6
      *> rules: [2014-SR-11.10.2-6, 2002-SR-11.9.2-6, SR-11.10.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_10_2-6-legal
      *> source-format: fixed
      *>---
      *> §2023:11.10.3 SR6 (§2014:11.10.2 SR6, §2002:11.9.2 SR6): "The
      *> RECURSIVE clause shall not be specified if any program that
      *> directly or indirectly contains this program is an initial
      *> program." S19IOUT is initial and contains S19ILEAF indirectly:
      *> S19IMID, which has no attribute, stands between the two. Fails
      *> if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IOUT IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19IMID.
       PROCEDURE DIVISION.
           GOBACK.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. S19ILEAF IS RECURSIVE.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM S19ILEAF.
       END PROGRAM S19IMID.
       END PROGRAM S19IOUT.
