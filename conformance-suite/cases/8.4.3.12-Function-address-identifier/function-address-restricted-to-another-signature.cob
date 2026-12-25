      *>--- conformance-case
      *> id: function-address-restricted-to-another-signature
      *> rules: [GR-8.4.3.12.4-3, 2014-GR-8.4.2.12.3-3]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The rule
      *>    gives the prototype of the address, which SET requires of
      *>    the source text"}
      *> control: set_function_pointer_of_the_same_signature
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR3 (§2014:8.4.2.12.3 GR3): the
      *> function-address-identifier "has the characteristics of a
      *> function-pointer restricted to function-prototype-name-1". P1
      *> is restricted to FARS1, which has no parameter; FARS2 has one,
      *> so the signatures differ and SET refuses it (§2023:14.9.39.3
      *> SR20).
      *> A compiler that compares only the prototypes of two pointer
      *> items fails.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FARS1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION FARS1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FARS2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       F-P.
           MOVE A TO R
           GOBACK.
       END FUNCTION FARS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FARSN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FARS1
           FUNCTION FARS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE FUNCTION-POINTER TO FARS1.
       PROCEDURE DIVISION.
       M-P.
<<         SET P1 TO ADDRESS OF FUNCTION FARS2
           IF P1 NOT = NULL
               DISPLAY "SAME SIGNATURE"
           END-IF
           STOP RUN.
       END PROGRAM FARSN.
