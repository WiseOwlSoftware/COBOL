      *>--- conformance-case
      *> id: call-exception-without-its-phrase-ignores-not-on-exception-85
      *> rules: [1985-GR-X.5.2.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.4 GR3b: "If the ON OVERFLOW or ON EXCEPTION phrase
      *> is not specified in the CALL statement, the NOT ON EXCEPTION
      *> phrase, if specified, is ignored."
      *> No program CNPNONE exists, so it cannot be made available, and
      *> the CALL statement has the NOT ON EXCEPTION phrase alone. All
      *> other effects are the implementor's: whether the run unit goes
      *> on or ends, WRONG is not shown. Nothing is displayed after the
      *> CALL statement for that reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNPMAIN.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "BEFORE".
           CALL "CNPNONE"
               NOT ON EXCEPTION DISPLAY "WRONG"
           END-CALL.
           STOP RUN.
