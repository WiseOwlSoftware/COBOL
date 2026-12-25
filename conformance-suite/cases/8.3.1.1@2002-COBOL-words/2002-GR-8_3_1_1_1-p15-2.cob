      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p15-2
      *> rules: [2002-GR-8.3.1.1.1-p15, 2014-GR-8.3.1.1.1-p15,
      *>    2014-GR-8.3.1.1.1-p9, 2014-SR-8.3.1.1.1-p13,
      *>    2002-SR-8.3.1.1.1-p13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 p15 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A method-name literal on an object reference typed to the class
      *> (no ENTRY-CONVENTION clause, so the COBOL naming convention of
      *> 8.3.1.1.1 applies) is treated as a COBOL word: lowercase
      *> "greet" reaches METHOD-ID Greet.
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
           INVOKE G "greet" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM Main.
