      *>--- conformance-case
      *> id: SR-11_6_3-1
      *> rules: [SR-11.6.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.6.3 SR1 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           DISPLAY "INTERFACE AS LITERAL OK"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1 AS "ExternalIface".
       END INTERFACE IFACE1.
