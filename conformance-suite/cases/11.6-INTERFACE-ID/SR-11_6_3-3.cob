      *>--- conformance-case
      *> id: SR-11_6_3-3
      *> rules: [SR-11.6.3-3, GR-9.3.10-p1, 2014-SR-11.6.2-3,
      *>    2014-GR-9.3.10-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR3 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.6.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
       END METHOD GREET.
       END INTERFACE IBASE.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IDERIV INHERITS FROM IBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
       END METHOD SHOUT.
       END INTERFACE IDERIV.
       IDENTIFICATION DIVISION.
       CLASS-ID. CGREET INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBASE
           INTERFACE IDERIV.
       OBJECT.
           IMPLEMENTS IDERIV.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE "HELLO" TO LS-R.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE "WORLD" TO LS-R.
       END METHOD SHOUT.
       END OBJECT.
       END CLASS CGREET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CGREET
           INTERFACE IBASE
           INTERFACE IDERIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IDERIV.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE CGREET "NEW" RETURNING OBJ
           INVOKE OBJ "GREET" RETURNING W
           DISPLAY W
           INVOKE OBJ "SHOUT" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
