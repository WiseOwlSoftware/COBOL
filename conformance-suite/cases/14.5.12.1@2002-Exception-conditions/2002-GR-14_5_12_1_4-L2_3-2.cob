      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_3-2
      *> rules: [2002-GR-14.5.12.1.4-L2.3, 2014-GR-14.6.12.1.4-L2.3,
      *>    GR-14.6.13.1.5-L2.3, 2002-GR-7.2.19.3-4, 2002-GR-7.2.3-4,
      *>    2014-GR-7.3.3-4, GR-7.3.4-5]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GRL2.3 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "However, if no applicable class or interface is specified in
      *> the RAISING phrase of the procedure division header in the
      *> activating element, the RAISING phrase is EXCEPTION
      *> EC-OO-EXCEPTION, instead of LAST EXCEPTION." The header of
      *> MIDP has no RAISING phrase; the header of MIDP2 names EXCA, a
      *> class unrelated to EXCB, the class of the object. Each time
      *> EC-OO-EXCEPTION reaches MAINP. Fails (OBJECT DECLARATIVE) if
      *> the object is passed on because there is a RAISING phrase.
      *> "Otherwise, if a PROPAGATE ON directive is in effect for the
      *> activating runtime element": for MIDP3 it is not, and the
      *> header names EXCB, the class of the object. The last rule of
      *> the list applies: it is as if LOWP had raised
      *> EC-OO-EXCEPTION, which then exists in MIDP3. Its USE
      *> procedure runs, MIDP3 goes on, and nothing reaches MAINP. A
      *> compiler that passes the object on because the header names
      *> its class displays OBJECT DECLARATIVE.
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OBJ-SEC SECTION.
           USE AFTER EXCEPTION OBJECT EXCB.
       OBJ-PARA.
           DISPLAY "OBJECT DECLARATIVE"
           STOP RUN.
       OO-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY "EC-OO-EXCEPTION DECLARATIVE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           CALL "MIDP"
           DISPLAY "AFTER MIDP"
           CALL "MIDP2"
           DISPLAY "AFTER MIDP2"
           CALL "MIDP3"
           DISPLAY "AFTER MIDP3"
           STOP RUN.
       END PROGRAM MAINP.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP.
       PROCEDURE DIVISION.
       MID-PARA.
           CALL "LOWP"
           DISPLAY "MID CONTINUED"
           GOBACK.
       END PROGRAM MIDP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA.
       PROCEDURE DIVISION RAISING EXCA.
       MID-PARA.
           CALL "LOWP"
           DISPLAY "MID2 CONTINUED"
           GOBACK.
       END PROGRAM MIDP2.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDP3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCB.
       PROCEDURE DIVISION RAISING EXCB.
       DECLARATIVES.
       OO-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY "MID3 EC-OO-EXCEPTION"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MID-SEC SECTION.
       MID-PARA.
           CALL "LOWP"
           DISPLAY "MID3 CONTINUED"
           GOBACK.
       END PROGRAM MIDP3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE EXCB.
       PROCEDURE DIVISION RAISING EXCB.
       LOW-PARA.
           INVOKE EXCB "NEW" RETURNING OB
           GOBACK RAISING OB.
       END PROGRAM LOWP.
