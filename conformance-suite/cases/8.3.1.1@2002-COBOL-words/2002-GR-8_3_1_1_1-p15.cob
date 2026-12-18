      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p15
      *> rules: [2002-GR-8.3.1.1.1-p15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p15 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter INHERITS Base.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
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
