      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_1-1-stop
      *> rules: [2014-GR-14.6.12.1.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
       >>TURN EC-USER-ALPHA CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NN4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DU SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ALPHA.
       DU1.
           DISPLAY "USER DECL"
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M1.
           DISPLAY "START"
           RAISE EXCEPTION EC-USER-ALPHA
           DISPLAY "WRONG AFTER RAISE"
           STOP RUN.
