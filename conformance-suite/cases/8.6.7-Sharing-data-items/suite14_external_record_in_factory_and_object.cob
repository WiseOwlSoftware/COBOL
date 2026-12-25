      *>--- conformance-case
      *> id: suite14_external_record_in_factory_and_object
      *> rules: [2002-GR-8.6.6-1, 2014-GR-8.6.6-1, GR-8.6.7-1,
      *>    2002-GR-8.6.2-p7, 2014-GR-8.6.2-p7, GR-8.6.3-p7,
      *>    2002-GR-13.16.20.3-1, 2014-GR-13.18.22.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.6.6 item 1 (§2002:8.6.6, §2023:8.6.7): "The data
      *> content of an external data record may be referenced from any
      *> runtime element provided that the runtime element has
      *> described that record."
      *> The program, the factory definition and the instance
      *> definition each describe the external record. Each reads what
      *> the one before it stored.
       IDENTIFICATION DIVISION.
       CLASS-ID. KW1D4B693 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RW1D4B693 EXTERNAL.
           02  XF PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FACTORY READS " XF
           MOVE "fac" TO XF.
       END METHOD SF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RW1D4B693 EXTERNAL.
           02  XO PIC X(3).
       PROCEDURE DIVISION.
       METHOD-ID. SO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "INSTANCE READS " XO
           MOVE "obj" TO XO.
       END METHOD SO.
       END OBJECT.
       END CLASS KW1D4B693.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1D4B693.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KW1D4B693.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RW1D4B693 EXTERNAL.
           02  XA PIC X(3).
       01  O USAGE OBJECT REFERENCE KW1D4B693.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "pgm" TO XA
           INVOKE KW1D4B693 "SF"
           DISPLAY "PROGRAM READS " XA
           INVOKE KW1D4B693 "NEW" RETURNING O
           INVOKE O "SO"
           DISPLAY "PROGRAM READS " XA
           STOP RUN.
       END PROGRAM W1D4B693.
