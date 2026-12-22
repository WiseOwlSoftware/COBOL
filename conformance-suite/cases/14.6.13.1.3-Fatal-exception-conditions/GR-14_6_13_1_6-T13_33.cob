      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_33
      *> rules: [GR-14.6.13.1.3-5, GR-14.6.13.1.6-T13.33]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.3. EC-FLOW-GLOBAL-EXIT is fatal: its
      *> declarative completes and the run unit ends. An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds.
       >>TURN EC-FLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13GX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       D1-P.
           DISPLAY "FLOW "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "BEFORE".
           RAISE EXCEPTION EC-FLOW-GLOBAL-EXIT.
           DISPLAY "NOT FATAL".
           STOP RUN.
