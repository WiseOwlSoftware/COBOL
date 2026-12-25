      *>--- conformance-case
      *> id: set-program-pointer-other-signature
      *> rules: [SR-14.9.39.3-22, 2014-SR-14.9.35.2-22,
      *>    2002-SR-14.8.35.2-21,
      *>    GR-13.18.60.4-25, 2014-GR-13.18.60.3-24, 2002-GR-13.16.58.3-17]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Syntax rule 22 of the SET statement (21 in 2002) refuses the address that this rule keeps out of the pointer."}
      *> control: set-program-pointer-other-signature-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR22. The program-pointers of the marked SET
      *> statement are restricted to program-prototypes whose formal
      *> parameters differ, so the two signatures are not the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSGA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       END PROGRAM SETSGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSGB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-B PIC X(9).
       PROCEDURE DIVISION USING L-B.
       END PROGRAM SETSGB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SETSGA
           PROGRAM SETSGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TA IS TYPEDEF USAGE PROGRAM-POINTER TO SETSGA.
       01  TB IS TYPEDEF USAGE PROGRAM-POINTER TO SETSGB.
       01  PA TYPE TA.
       01  PB TYPE TB.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET PA TO PB
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETSGM.
