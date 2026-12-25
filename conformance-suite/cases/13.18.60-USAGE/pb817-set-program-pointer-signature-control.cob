      *>--- conformance-case
      *> id: pb817-set-program-pointer-signature-control
      *> rules: [GR-13.18.60.4-25, SR-14.9.39.3-22,
      *>    2014-GR-13.18.60.3-24, 2014-SR-14.9.35.2-22,
      *>    2002-SR-14.8.35.2-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb817-set-program-pointer-signature: identifier-8 is
      *> a program-pointer of the same signature.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPPTGT IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM NEGPPTGT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPP06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM NEGPPTGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO NEGPPTGT.
       01 PPR TYPE PPT.
       01 PPU TYPE PPT.
       PROCEDURE DIVISION.
       MAIN.
           SET PPR TO PPU
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM NEGPP06.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPPTGT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM NEGPPTGT.
