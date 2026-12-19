      *>--- conformance-case
      *> id: pb6235_skeleton_rules_legal
      *> rules: [SR-11.7.3-3, SR-11.7.3-9, SR-11.8.3-2, SR-8.4.3.9.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6235, PB6236, PB6237 - the control of the refusals
      *> that follow from the parameterized definition's rules (11.7.3
      *> SR3 / SR9, 11.8.3 SR2, 8.4.3.9.3 SR7, 11.3.4 GR6): an
      *> UNEXPANDED parameterized class and interface that obey them
      *> are accepted, including the pairs that turn on a parameter-name
      *> and are asked of each expansion (9.3.8.2.4: "as if the actual
      *> parameter classes or interfaces were substituted").
      *>   cite.py: OK  9.3.8.2.4  (General rules)
      *> P6235LK (USING T) overrides SAY and PUT of its written
      *> superclass P6235LB with conforming headers, takes the formal T
      *> where P6235LB's TAKE takes the class P6235LV (the same
      *> description when T names P6235LV), implements P6235LI with
      *> SPEAK, and writes GET and SET PROPERTY BAL with one
      *> description.  P6235LF (USING B) overrides SHOW of a superclass
      *> that is the parameter-name B: what B names is known only in an
      *> expansion, so nothing is asked of the OVERRIDE here, nor of
      *> the SPEAK its OBJECT and FACTORY IMPLEMENTS P6235LI require
      *> and an actual B may define (PB6236 review R1-1).  P6235LP
      *> is a parameterized interface inheriting P6235LI.  Nothing
      *> expands any of them and the index-name IX is no parameter-name,
      *> so the program only displays PB6235-OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235LM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PB6235-OK".
           STOP RUN.
       END PROGRAM P6235LM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6235LI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE P6235LI.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6235LV.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P6235LV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       METHOD-ID. PUT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  V-E PIC ZZZ9.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           MOVE V TO V-E
           DISPLAY V-E.
       END METHOD PUT.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE P6235LV.
       PROCEDURE DIVISION USING R.
           CONTINUE.
       END METHOD TAKE.
       END OBJECT.
       END CLASS P6235LB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LK INHERITS FROM P6235LB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235LB
           CLASS T
           INTERFACE P6235LI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS P6235LI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       01 TB.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       METHOD-ID. SAY OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       METHOD-ID. PUT OVERRIDE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  V-E PIC ZZZ9.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           MOVE V TO V-E
           DISPLAY V-E.
       END METHOD PUT.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING R.
           CONTINUE.
       END METHOD TAKE.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MOVE LK-V TO W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS P6235LK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LF INHERITS FROM B USING B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B
           INTERFACE P6235LI.
       IDENTIFICATION DIVISION.
       FACTORY.
       IMPLEMENTS P6235LI.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS P6235LI.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "FORMAL BASE".
       END METHOD SHOW.
       END OBJECT.
       END CLASS P6235LF.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6235LP INHERITS FROM P6235LI USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P6235LI
           CLASS T.
       END INTERFACE P6235LP.
