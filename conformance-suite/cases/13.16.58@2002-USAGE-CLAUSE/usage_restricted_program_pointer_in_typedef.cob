      *>--- conformance-case
      *> id: usage_restricted_program_pointer_in_typedef
      *> rules: [SR-13.18.60.3-19, 2014-SR-13.18.60.2-19,
      *>    2002-SR-13.16.58.2-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR19: "If program-prototype-name-1 is
      *> specified, the TYPEDEF clause shall be specified for the
      *> subject of the entry."
      *> The control of g2002-program-pointer-to-no-typedef: the same
      *> program with the violation removed (the entry specifies the
      *> TYPEDEF clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C024 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM C5C024.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C025.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM C5C024.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP TYPEDEF USAGE PROGRAM-POINTER TO C5C024.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM C5C025.
