      *>--- conformance-case
      *> id: GR-14_6_13_1_1-p5
      *> rules: [GR-14.6.13.1.1-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.1. EXCEPTION-STATUS names the newest condition
      *> (determination D-LAST-EXCEPTION-NEWEST). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       >>TURN EC-USER-A EC-USER-B CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-A.
       D1.
           DISPLAY "A1 [" FUNCTION EXCEPTION-STATUS "]".
           RAISE EXCEPTION EC-USER-B.
           DISPLAY "A2 [" FUNCTION EXCEPTION-STATUS "]".
       E SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-B.
       E1.
           DISPLAY "B [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           RAISE EXCEPTION EC-USER-A.
           DISPLAY "M [" FUNCTION EXCEPTION-STATUS "]".
           STOP RUN.
