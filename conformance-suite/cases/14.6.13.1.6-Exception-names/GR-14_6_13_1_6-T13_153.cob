      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_153
      *> rules: [GR-14.6.13.1.6-T13.153]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 (GR-14.6.13.1.6-T13.153): "EC-USER | |
      *> User-defined exception condition"
      *> USE and WHEN naming EC-USER select the raised level-3
      *> conditions: without it no CAUGHT or WHEN line prints.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EU.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
       D-P.
           DISPLAY "CAUGHT " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       M SECTION.
       M-P.
           RAISE EXCEPTION EC-USER-ONE
           PERFORM
               RAISE EXCEPTION EC-USER-TWO
           WHEN EC-USER
               DISPLAY "WHEN " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-PERFORM
           DISPLAY "AFTER"
           STOP RUN.
