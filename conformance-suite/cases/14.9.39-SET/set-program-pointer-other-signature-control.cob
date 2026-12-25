      *>--- conformance-case
      *> id: set-program-pointer-other-signature-control
      *> rules: [SR-14.9.39.3-22, 2014-SR-14.9.35.2-22,
      *>    2002-SR-14.8.35.2-21, GR-13.18.60.4-25,
      *>    2014-GR-13.18.60.3-24, 2002-GR-13.16.58.3-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-program-pointer-other-signature: the two
      *> program-prototypes have the same signature.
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
       01  L-B PIC 9(4).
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
           SET PA TO PB
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM SETSGM.
