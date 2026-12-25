      *>--- conformance-case
      *> id: 2014-SR-11_9_2-1-2
      *> rules: [2014-SR-11.9.2-1, 2002-SR-11.8.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: l1c20-options-clause-no-period-control
      *> source-format: fixed
      *>---
      *> §2014:11.9.2 SR1 (§2002:11.8.2 SR1): "One of the separator
      *> periods in the general format may be omitted if none of the
      *> clauses in the OPTIONS paragraph is specified." Here a clause
      *> is specified, and the first period, the one after OPTIONS, is
      *> omitted. l1c20-options-clause-no-period omits the closing one.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18M.
<<     OPTIONS ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
