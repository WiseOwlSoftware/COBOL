      *>--- conformance-case
      *> id: pb4107-call-byref-pointer-two-types
      *> rules: [SR-14.8.2.3.2-p2, 2014-SR-14.8.1.2.1-p2,
      *>    2002-SR-14.7.1.2.1-p2,
      *>    GR-14.8.2.3.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the TYPE
      *>    clauses of the argument and of the formal parameter are in
      *>    the compilation group"}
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
      *> F and PC are program-pointers restricted to one prototype, of
      *> the types TB and TC. Two type-names are two types
      *> (§2023:8.5.3.1), so PC is not of the type of F.
      *> Fails if only the category of two program-pointers, or only
      *> the prototype they are restricted to, is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107N IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM P4107N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4107N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO P4107N.
       LINKAGE SECTION.
       01  F TYPE TB.
       PROCEDURE DIVISION USING F.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S4107N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107N
           PROGRAM S4107N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB TYPEDEF USAGE PROGRAM-POINTER TO P4107N.
       01  TC TYPEDEF USAGE PROGRAM-POINTER TO P4107N.
       01  PB TYPE TB.
       01  PC TYPE TC.
       01  PU USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PB TO NULL
           SET PC TO NULL
           SET PU TO NULL
<<         CALL S4107N USING BY REFERENCE PC
           GOBACK.
       END PROGRAM T4107N.
