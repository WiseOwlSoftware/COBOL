      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_1-2
      *> rules: [2002-SR-14.7.1.2.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.1 SR2 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Per
      *> the settled audit, REPOSITORY PROGRAM SUBP must name a program
      *> defined earlier in the compilation group, so SUBP must precede
      *> MAINP; SR2 then holds since both use IFACE; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: an object reference is passed BY REFERENCE
      *> only by the program-prototype CALL (§2002:14.8.4.2 SR11), here
      *> CALL "SUBP" AS NESTED of a directly contained program (SR13),
      *> which has no configuration section (§2002:12.2.2 SR1 of the
      *> configuration section); the activating program is the first
      *> program definition.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION.
           SET WS-OBJ TO NULL
           CALL "SUBP" AS NESTED USING WS-OBJ
           IF WS-OBJ = NULL
               DISPLAY "CALLER SEES NULL"
           ELSE
               DISPLAY "CALLER SEES OBJECT"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OBJ USAGE OBJECT REFERENCE IFACE.
       PROCEDURE DIVISION USING LS-OBJ.
           IF LS-OBJ = NULL
               DISPLAY "CALLEE GOT NULL"
           ELSE
               DISPLAY "CALLEE GOT OBJECT"
           END-IF
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
