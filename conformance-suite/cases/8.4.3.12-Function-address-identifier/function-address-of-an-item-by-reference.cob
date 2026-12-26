      *>--- conformance-case
      *> id: function-address-of-an-item-by-reference
      *> rules: [SR-14.8.2.3.2-p2, 2014-SR-14.8.1.2.1-p2,
      *>    GR-8.4.3.12.4-3, 2014-GR-8.4.2.12.3-3]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The rule gives the
      *>    prototype of the address, which the rules of an argument
      *>    require of the source text"}
      *> control: function-address-argument-of-another-prototype-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 (§2014:14.8.1.2.1): "If either is a
      *> restricted pointer, both shall be restricted". The parameter
      *> is restricted to FADDRA. The address of the function that the
      *> content of WN names is restricted to no prototype
      *> (§2023:8.4.3.12.4 GR3, §2014:8.4.2.12.3 GR3: only
      *> function-prototype-name-1 restricts it), so it is no argument
      *> BY REFERENCE.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRX IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION FADDRX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRS IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO FADDRA.
       PROCEDURE DIVISION USING L-FP.
       END PROGRAM FADDRS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA
           FUNCTION FADDRX
           PROGRAM FADDRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC X(8) VALUE "FADDRA".
       PROCEDURE DIVISION.
<<         CALL FADDRS USING BY REFERENCE ADDRESS OF FUNCTION WN
           STOP RUN.
       END PROGRAM FADDRM.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0007" TO R
           GOBACK.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO R
           GOBACK.
       END FUNCTION FADDRX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC X(4).
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO FADDRA.
       PROCEDURE DIVISION USING L-FP.
           MOVE FUNCTION L-FP () TO N
           DISPLAY "FADDRS " N
           GOBACK.
       END PROGRAM FADDRS.
