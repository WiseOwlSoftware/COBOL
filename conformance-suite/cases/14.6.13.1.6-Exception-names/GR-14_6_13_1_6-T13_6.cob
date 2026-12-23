      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_6
      *> rules: [GR-14.6.13.1.6-T13.6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6. A nonfatal name raised under TURN: the
      *> handler runs, then execution continues. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       >>TURN EC-BOUND-FUNC-RET-VALUE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BFRV.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       D1.
           DISPLAY "H [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           RAISE EXCEPTION EC-BOUND-FUNC-RET-VALUE.
           DISPLAY "AFTER".
           STOP RUN.
