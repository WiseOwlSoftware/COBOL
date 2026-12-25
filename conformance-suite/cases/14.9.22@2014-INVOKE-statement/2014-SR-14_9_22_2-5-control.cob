      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-5-control
      *> rules: [2014-SR-14.9.22.2-5, 2002-SR-14.8.22.2-5,
      *>    SR-14.9.23.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_9_22_2-5:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. DK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FMETH.
       PROCEDURE DIVISION.
           DISPLAY "FMETH"
           GOBACK.
       END METHOD FMETH.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. IMETH.
       PROCEDURE DIVISION.
           DISPLAY "IMETH"
           GOBACK.
       END METHOD IMETH.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
           DISPLAY "BYREF " "OK"
           GOBACK.
       END METHOD BYREF.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LN.
           DISPLAY "BYVAL"
           GOBACK.
       END METHOD BYVAL.
       END OBJECT.
       END CLASS DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DK.
       01 N PIC S9(4) BINARY VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK "NEW" RETURNING O
           INVOKE O "BYVAL" USING BY VALUE N
           STOP RUN.
       END PROGRAM DPROG-C.
