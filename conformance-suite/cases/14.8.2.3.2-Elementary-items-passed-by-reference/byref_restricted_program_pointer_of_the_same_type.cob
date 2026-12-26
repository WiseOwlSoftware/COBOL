      *>--- conformance-case
      *> id: byref_restricted_program_pointer_of_the_same_type
      *> rules: [SR-14.8.2.3.2-p2, 2014-SR-14.8.1.2.1-p2,
      *>    2002-SR-14.7.1.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2: "If either the argument or the formal
      *> parameter is of class pointer, the corresponding formal
      *> parameter or argument shall be of class pointer and the
      *> corresponding items shall be of the same category. If either
      *> is a restricted pointer, both shall be restricted and of the
      *> same type." (§2002:14.7.1.2.1 and §2014:14.8.1.2.1 say the
      *> same.)
      *> PB and F are program-pointers of the type TB: the CALL conforms
      *> and the called program runs. The control of
      *> pb4107-call-byref-pointer-two-types and of
      *> byref-unrestricted-program-pointer-argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPCP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM BYRPCP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM BYRPCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO BYRPCP.
       LINKAGE SECTION.
       01  F TYPE TB.
       PROCEDURE DIVISION USING F.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM BYRPCS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPCT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM BYRPCP
           PROGRAM BYRPCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO BYRPCP.
       01  TC TYPEDEF USAGE PROGRAM-POINTER TO BYRPCP.
       01  PB TYPE TB.
       01  PC TYPE TC.
       01  PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PB TO NULL
           SET PC TO NULL
           SET PU TO NULL
           CALL BYRPCS USING BY REFERENCE PB
           GOBACK.
       END PROGRAM BYRPCT.
