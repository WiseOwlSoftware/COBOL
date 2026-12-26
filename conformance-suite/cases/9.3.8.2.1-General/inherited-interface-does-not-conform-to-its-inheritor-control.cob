      *>--- conformance-case
      *> id: inherited-interface-does-not-conform-to-its-inheritor-control
      *> rules: [2002-GR-9.3.7.1-p1, 2014-GR-9.3.8.1-p1,
      *>    GR-9.3.8.2.1-p1, 2002-SR-14.8.35.2-10,
      *>    2014-SR-14.9.35.2-10, SR-14.9.39.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of the test inherited-interface-does-not-conform-to-
      *> its-inheritor: the same program with the operands of the SET
      *> statement the other way: IHNMORE, which inherits from IHNBASE,
      *> conforms to it.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHNBASE.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IHNBASE.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHNMORE INHERITS FROM IHNBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IHNBASE.
       PROCEDURE DIVISION.
       METHOD-ID. PONG.
       PROCEDURE DIVISION.
       END METHOD PONG.
       END INTERFACE IHNMORE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IHNPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IHNBASE
           INTERFACE IHNMORE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-BASE USAGE OBJECT REFERENCE IHNBASE.
       01 R-MORE USAGE OBJECT REFERENCE IHNMORE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET R-BASE TO R-MORE
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM IHNPRG.
