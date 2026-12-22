*>--- conformance-case
*> id: pb7701_override_aligned
*> rules: [GR-9.3.8.2.3-3, GR-9.3.8.2.3-6, 2014-GR-9.3.5.2-6,
*>    2014-GR-9.3.8.1.2-3, 2014-GR-9.3.8.1.2-6]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7701. The list of clauses two corresponding items shall describe alike has no ALIGNED before COBOL-2023:
      *> §2002:9.3.7.1.2 GR3 and GR6, §2014:9.3.8.1.2 GR3 and GR6; §2023:9.3.8.2.3 GR3 and GR6 names it first.
      *> So a method whose formal parameter and returning item are not ALIGNED overrides one whose are (11.7.3 SR9), and is the one
      *> an INVOKE through a reference to the superclass activates.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701AP INHERITS FROM BASE.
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
       01 R PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION USING L RETURNING R.
           MOVE L TO R
           DISPLAY "BASE " L.
       END METHOD M.
       END OBJECT.
       END CLASS PB7701AP.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7701BP INHERITS FROM PB7701AP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701AP.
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
       END CLASS PB7701BP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7701OP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7701AP
           CLASS PB7701BP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE PB7701AP.
       01 A PIC 1(4) USAGE BIT ALIGNED VALUE B"1010".
       01 B PIC 1(4) USAGE BIT ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB7701BP "NEW" RETURNING T
           INVOKE T "M" USING A RETURNING B
           DISPLAY "B=" B
           STOP RUN.
       END PROGRAM PB7701OP.
