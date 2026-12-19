      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p15
      *> rules: [2002-GR-8.3.1.1.1-p15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p15 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> the naming convention and mapping to be used for the
      *> method-name is determined by the entry convention of the class
      *> or interface that contains the method; what the text leaves to
      *> the implementor, which this test does not show: Entry
      *> conventions are system-names (8.3.1.1.2:
      *> 'entry-convention-name'), and p9 says 'the implementor defines
      *> the mapping' of externalized names. Which conventions exist and
      *> how each maps method-names is left open, so only acceptance of
      *> both INVOKE forms is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Greet.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "HELLO" TO R.
       END METHOD Greet.
       END OBJECT.
       END CLASS Greeter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE Greeter.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE Greeter "New" RETURNING G
           MOVE SPACES TO W
           INVOKE G "Greet" RETURNING W
           DISPLAY W
           SET U TO G
           MOVE SPACES TO W
           INVOKE U "Greet" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM Main.
