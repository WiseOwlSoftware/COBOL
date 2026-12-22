*>--- conformance-case
*> id: pb7701-invoke-argument-aligned
*> rules: [GR-9.3.6-L3.3]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. The list of clauses two corresponding items shall describe alike has no ALIGNED before COBOL-2023:
      *> §2002:14.7.1.2.1 SRL2.2, §2014:9.3.6 GRL3.3e and §2014:14.8.1.2.1 SRL2.2; §2023:9.3.6 GRL3.3e and §2023:14.8.2.3.2 GRL2.2 names it first.
      *> So the argument, which is not ALIGNED, matches no method M whose formal parameter is.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701IN INHERITS FROM BASE.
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
       END CLASS PB7701IN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701JN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7701IN.
       01 U USAGE OBJECT REFERENCE.
       01 A PIC 1(4) USAGE BIT VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7701IN "NEW" RETURNING T
           INVOKE T "M" USING A
           SET U TO T
           INVOKE U "M" USING A
           STOP RUN.
       END PROGRAM PB7701JN.
