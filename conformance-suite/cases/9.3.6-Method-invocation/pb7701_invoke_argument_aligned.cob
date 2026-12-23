*>--- conformance-case
*> id: pb7701_invoke_argument_aligned
*> rules: [GR-9.3.6-L3.3, GR-14.8.2.3.2-L2.2, 2014-GR-9.3.6-L3.3]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. The list of clauses two corresponding items shall describe alike has no ALIGNED before COBOL-2023:
      *> §2002:14.7.1.2.1 SRL2.2, §2014:9.3.6 GRL3.3e and §2014:14.8.1.2.1 SRL2.2; §2023:9.3.6 GRL3.3e and §2023:14.8.2.3.2 GRL2.2 names it first.
      *> So M is invoked, through the typed reference at compile time and through the universal one at run time, though only its formal
      *> parameter is ALIGNED: both are one-byte bit items at a byte boundary (level 1).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701IP INHERITS FROM BASE.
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
       END CLASS PB7701IP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701JP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7701IP.
       01 U USAGE OBJECT REFERENCE.
       01 A PIC 1(4) USAGE BIT VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7701IP "NEW" RETURNING T
           INVOKE T "M" USING A
           SET U TO T
           INVOKE U "M" USING A
           STOP RUN.
       END PROGRAM PB7701JP.
