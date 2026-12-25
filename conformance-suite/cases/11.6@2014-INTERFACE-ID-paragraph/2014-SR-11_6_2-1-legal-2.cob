      *>--- conformance-case
      *> id: 2014-SR-11_6_2-1-legal-2
      *> rules: [2014-SR-11.6.2-1, SR-11.6.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR1 (§2014:11.6.2 SR1): "Literal-1 shall be an
      *> alphanumeric literal or a national literal and shall be neither
      *> a figurative constant nor a zero-length literal." Literal-1 is
      *> national here. Fails if it is refused.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1621 AS N"X1621".
       END INTERFACE I1621.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1621M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1621M.
