      *>--- conformance-case
      *> id: 2002-SR-8_4_2_9_2-6-2
      *> rules: [2002-SR-8.4.2.9.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR6 (Object property). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.4.2.9.2 SR6: a property used as a receiving item has the
      *> description of the set method's USING parameter, PIC 9(3)V9, and
      *> may stand wherever such an item is a valid receiving item: MOVE
      *> truncates to one decimal, COMPUTE ROUNDED rounds to it, ADD GIVING
      *> truncates, and a COMPUTE too large for 9(3)V9 takes ON SIZE ERROR
      *> and leaves the property unchanged.
       IDENTIFICATION DIVISION.
       CLASS-ID. Acct INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RATE PIC 9(3)V9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Rate.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-IN PIC 9(3)V9.
       PROCEDURE DIVISION USING BY VALUE L-IN.
           MOVE L-IN TO W-RATE
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Rate.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-OUT PIC 9(3)V9.
       PROCEDURE DIVISION RETURNING L-OUT.
           MOVE W-RATE TO L-OUT
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Acct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acct
           PROPERTY Rate.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Acct.
       01 W-ED PIC ZZ9.9.
       PROCEDURE DIVISION.
           INVOKE Acct "New" RETURNING OBJ
           MOVE 12.37 TO Rate OF OBJ
           MOVE Rate OF OBJ TO W-ED
           DISPLAY "MOVE " W-ED
           COMPUTE Rate OF OBJ ROUNDED = 12.37
           MOVE Rate OF OBJ TO W-ED
           DISPLAY "RND  " W-ED
           ADD 1.26 1.26 GIVING Rate OF OBJ
           MOVE Rate OF OBJ TO W-ED
           DISPLAY "ADD  " W-ED
           COMPUTE Rate OF OBJ = 5000
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "NOSIZE"
           END-COMPUTE
           MOVE Rate OF OBJ TO W-ED
           DISPLAY "KEPT " W-ED
           STOP RUN.
       END PROGRAM Main.
