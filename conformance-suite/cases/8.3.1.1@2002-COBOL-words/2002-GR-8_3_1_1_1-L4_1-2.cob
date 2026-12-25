      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L4_1-2
      *> rules: [2002-GR-8.3.1.1.1-L4.1, 2014-GR-8.3.1.1.1-L2.1,
      *>    2014-GR-8.3.1.1.1-L4.1, 2002-GR-7.2.8.2-2,
      *>    2002-GR-8.3.1.1.1-L2.1, 2002-GR-11.8.5.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 GRL4.1 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A universal object reference: the method-name literal is
      *> treated as a COBOL word, so lowercase "greet" reaches GREET.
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
           SET U TO G
           MOVE SPACES TO W
           INVOKE U "greet" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM Main.
