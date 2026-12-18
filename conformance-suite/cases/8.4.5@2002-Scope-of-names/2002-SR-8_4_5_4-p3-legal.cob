      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p3-legal
      *> rules: [2002-SR-8.4.5.4-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.4 p3 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
