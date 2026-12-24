      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p3-legal
      *> rules: [2002-SR-8.4.5.4-p3, 2014-SR-8.4.5.4-p3, SR-8.4.6.5-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.4 p3 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.6.5 p3 is the same rule. Fails if one of the two
      *> signatures of the interface is refused, or another method is
      *> invoked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE CLS "GREET" RETURNING W
           DISPLAY W
           INVOKE CLS "PART" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. PART.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
       END METHOD PART.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS IFACE.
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
       METHOD-ID. PART.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-R PIC X(5).
       PROCEDURE DIVISION RETURNING LS-R.
           MOVE "BYE" TO LS-R.
       END METHOD PART.
       END FACTORY.
       END CLASS CLS.
