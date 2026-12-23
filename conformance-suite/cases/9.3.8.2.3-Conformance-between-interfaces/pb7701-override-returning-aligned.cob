*>--- conformance-case
*> id: pb7701-override-returning-aligned
*> rules: [GR-9.3.8.2.3-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. The list of clauses two corresponding items shall describe alike has no ALIGNED before COBOL-2023:
      *> §2002:9.3.7.1.2 GR3 and GR6, §2014:9.3.8.1.2 GR3 and GR6; §2023:9.3.8.2.3 GR3 and GR6 names it first.
      *> So the overriding returning item, which is not ALIGNED, does not conform to the overridden one.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701AR INHERITS FROM BASE.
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
       01 L PIC 1(4) USAGE BIT.
       01 R PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L RETURNING R.
           MOVE L TO R
           DISPLAY "BASE " L.
       END METHOD M.
       END OBJECT.
       END CLASS PB7701AR.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701BR INHERITS FROM PB7701AR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701AR.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4) USAGE BIT.
       01 R PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION USING L RETURNING R.
           MOVE B"0110" TO R
           DISPLAY "SUB " L.
       END METHOD M.
       END OBJECT.
       END CLASS PB7701BR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701OR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701AR
           CLASS PB7701BR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7701AR.
       01 A PIC 1(4) USAGE BIT VALUE B"1010".
       01 B PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7701BR "NEW" RETURNING T
           INVOKE T "M" USING A RETURNING B
           DISPLAY "B=" B
           STOP RUN.
       END PROGRAM PB7701OR.
