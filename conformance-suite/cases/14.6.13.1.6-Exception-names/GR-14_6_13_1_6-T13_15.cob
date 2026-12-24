      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_15
      *> rules: [GR-14.6.13.1.6-T13.15, GR-14.6.13.1.6-T13.16,
      *>     GR-14.6.13.1.6-T13.29]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6. Level-2 names of Table 13 turned on and
      *> raised. An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds.
       >>TURN EC-CONTINUE CHECKING ON
       >>TURN EC-EXTERNAL-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-CONTINUE.
       D1.
           DISPLAY "H [" FUNCTION EXCEPTION-STATUS "]".
           RESUME AT NEXT STATEMENT.
       E SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-IMP.
       E1.
           DISPLAY "X [" FUNCTION EXCEPTION-STATUS "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           CONTINUE AFTER N SECONDS.
           DISPLAY "c1".
           RAISE EXCEPTION EC-CONTINUE-IMP.
           DISPLAY "c2".
           RAISE EXCEPTION EC-EXTERNAL-IMP.
           DISPLAY "c3".
           STOP RUN.
