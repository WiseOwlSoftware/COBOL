*>--- conformance-case
*> id: pb7701_invoke_both_aligned
*> rules: [GR-9.3.6-L3.3, 2014-FMT-13.16.1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701, the control of pb7701-invoke-argument-aligned: both items are ALIGNED, which every edition admits.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701IC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L.
           DISPLAY "L=" L.
       END METHOD M.
       END OBJECT.
       END CLASS PB7701IC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701JC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7701IC.
       01 U USAGE OBJECT REFERENCE.
       01 A PIC 1(4) USAGE BIT ALIGNED VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7701IC "NEW" RETURNING T
           INVOKE T "M" USING A
           SET U TO T
           INVOKE U "M" USING A
           STOP RUN.
       END PROGRAM PB7701JC.
