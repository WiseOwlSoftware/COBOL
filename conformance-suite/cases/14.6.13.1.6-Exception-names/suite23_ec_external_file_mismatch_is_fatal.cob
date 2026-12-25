      *>--- conformance-case
      *> id: suite23_ec_external_file_mismatch_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.27]
      *> accept: {from: 2023}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-EXTERNAL-FILE-MISMATCH |
      *> Fatal | File control SELECT statements are not compatible".
      *> S23XFS describes the external file XF as S23XFM does and the
      *> CALL returns. S23XFT gives it the relative organization, so
      *> its CALL raises the condition. The procedure completes
      *> normally and the run unit ends there because the condition is
      *> fatal: S23XFT does not run and AFTER THE SECOND CALL does not
      *> print.
       >>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XFM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-FILE-MISMATCH.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S23XFS"
           DISPLAY "AFTER THE FIRST CALL"
           CALL "S23XFT"
           DISPLAY "AFTER THE SECOND CALL"
           STOP RUN.
       END PROGRAM S23XFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XFM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23XFS"
           GOBACK.
       END PROGRAM S23XFS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XFM.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23XFT"
           GOBACK.
       END PROGRAM S23XFT.
