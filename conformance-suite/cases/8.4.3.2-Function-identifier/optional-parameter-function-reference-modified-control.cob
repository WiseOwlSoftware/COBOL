      *>--- conformance-case
      *> id: optional-parameter-function-reference-modified-control
      *> rules: [SR-8.4.3.2.3-6, 2014-SR-8.4.2.2.2-6,
      *>    2002-SR-8.4.2.2.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of optional-parameter-function-reference-modified:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OPTFRMF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 R PIC X(8).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           IF A IS OMITTED
               MOVE "abcdefgh" TO R
           ELSE
               MOVE A TO R
           END-IF.
           GOBACK.
       END FUNCTION OPTFRMF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTFRMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OPTFRMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION OPTFRMF () (1:4) TO T4.
           DISPLAY T4.
           STOP RUN.
       END PROGRAM OPTFRMC.
