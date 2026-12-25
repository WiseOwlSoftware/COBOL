      *>--- conformance-case
      *> id: invoke-second-argument-omitted-not-optional-control
      *> rules: [2002-SR-14.8.22.2-17, 2014-SR-14.9.22.2-18,
      *>    SR-14.9.23.3-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invoke-second-argument-omitted-not-optional: the
      *> same program, where the omitted argument is that of A.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVOMI2L.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. REQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL A B.
           IF A IS OMITTED DISPLAY "A OMITTED" END-IF
           IF B = 7 DISPLAY "B IS 7" END-IF.
       END METHOD REQ.
       END FACTORY.
       END CLASS INVOMI2L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOMI2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVOMI2L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
           INVOKE INVOMI2L "REQ" USING OMITTED N.
           STOP RUN.
       END PROGRAM INVOMI2C.
