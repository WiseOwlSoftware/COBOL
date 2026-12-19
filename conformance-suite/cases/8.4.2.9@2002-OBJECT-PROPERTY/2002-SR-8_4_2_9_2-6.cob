      *>--- conformance-case
      *> id: 2002-SR-8_4_2_9_2-6
      *> rules: [2002-SR-8.4.2.9.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR6 (Object property). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. W-OUT is
      *> PIC 9(3), so its displayed form is the implementor's choice.
      *> SR6 still decides the values: 345 and 7; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Val.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-VAL PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE LS-VAL.
           MOVE LS-VAL TO WS-VAL.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY Val.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-VAL PIC 9(3).
       PROCEDURE DIVISION RETURNING LS-VAL.
           MOVE WS-VAL TO LS-VAL.
       END METHOD.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Val.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 W-ED PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING OBJ
           MOVE 12345 TO Val OF OBJ
           MOVE Val OF OBJ TO W-ED
           DISPLAY W-ED
           MOVE -7 TO Val OF OBJ
           MOVE Val OF OBJ TO W-ED
           DISPLAY W-ED
           STOP RUN.
       END PROGRAM Main.
