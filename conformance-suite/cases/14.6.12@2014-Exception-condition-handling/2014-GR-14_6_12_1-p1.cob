      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1-p1
      *> rules: [2014-GR-14.6.12.1-p1, 2014-GR-14.6.12.1-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1 p1; §2014:14.6.12.1 p2 (Exception condition
      *> handling). An output test: the program must translate and run
      *> at 2014 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2014 r31 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> The last exception status is the run unit's: MAIN reads the
      *> condition its callee raised, and the callee clears it for MAIN
      *> (2014 14.6.12.1 p2). The callee's indicator is its own: its
      *> unpropagated condition runs no declarative of MAIN (p1); the
      *> one GOBACK RAISING sets in MAIN does.
       >>TURN EC-USER-A EC-USER-B CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNIT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D1-P.
           DISPLAY "MAIN DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "0[" FUNCTION EXCEPTION-STATUS (1:12) "]"
           CALL "GSUB"
           DISPLAY "1[" FUNCTION EXCEPTION-STATUS (1:12) "]"
           CALL "GSUB2"
           DISPLAY "2[" FUNCTION EXCEPTION-STATUS (1:12) "]"
           CALL "GSUB3"
           DISPLAY "3[" FUNCTION EXCEPTION-STATUS (1:12) "]"
           STOP RUN.
       END PROGRAM GUNIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GSUB.
       PROCEDURE DIVISION.
       P.
           RAISE EXCEPTION EC-USER-A
           DISPLAY "IN SUB"
           EXIT PROGRAM.
       END PROGRAM GSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GSUB2.
       PROCEDURE DIVISION.
       P.
           SET LAST EXCEPTION TO OFF
           EXIT PROGRAM.
       END PROGRAM GSUB2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GSUB3.
       PROCEDURE DIVISION RAISING EC-USER-B.
       P.
           GOBACK RAISING EXCEPTION EC-USER-B.
       END PROGRAM GSUB3.
