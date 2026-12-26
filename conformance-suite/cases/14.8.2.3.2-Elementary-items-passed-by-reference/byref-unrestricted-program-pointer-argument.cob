      *>--- conformance-case
      *> id: byref-unrestricted-program-pointer-argument
      *> rules: [SR-14.8.2.3.2-p2, 2014-SR-14.8.1.2.1-p2,
      *>    2002-SR-14.7.1.2.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: byref_restricted_program_pointer_of_the_same_type
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2: "If either the argument or the formal
      *> parameter is of class pointer, the corresponding formal
      *> parameter or argument shall be of class pointer and the
      *> corresponding items shall be of the same category. If either
      *> is a restricted pointer, both shall be restricted and of the
      *> same type." (§2002:14.7.1.2.1 and §2014:14.8.1.2.1 say the
      *> same.)
      *> F is a restricted program-pointer and PU is not restricted.
      *> Fails if only the category of two program-pointers is
      *> compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPPP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM BYRPPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM BYRPPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO BYRPPP.
       LINKAGE SECTION.
       01  F TYPE TB.
       PROCEDURE DIVISION USING F.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM BYRPPS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYRPPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM BYRPPP
           PROGRAM BYRPPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO BYRPPP.
       01  TC TYPEDEF USAGE PROGRAM-POINTER TO BYRPPP.
       01  PB TYPE TB.
       01  PC TYPE TC.
       01  PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PB TO NULL
           SET PC TO NULL
           SET PU TO NULL
<<         CALL BYRPPS USING BY REFERENCE PU
           GOBACK.
       END PROGRAM BYRPPT.
