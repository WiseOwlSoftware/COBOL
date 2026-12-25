      *>--- conformance-case
      *> id: suite23_ec_external_data_mismatch_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.26, GR-14.8.4.2-p1, GR-14.9.4.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.8.4.2: "For each external file connector, the file
      *> status, linage and relative key data items shall be external
      *> data items and shall refer to the same corresponding storage
      *> in each runtime element for which the file connector is used";
      *> Table 13: "EC-EXTERNAL-DATA-MISMATCH | Fatal". S23XDS names
      *> the same external file status item as S23XDM and the CALL
      *> returns. S23XDT names another external item, so its CALL
      *> raises the condition. The procedure completes normally and the
      *> run unit ends there because the condition is fatal: S23XDT
      *> does not run and AFTER THE SECOND CALL does not print.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XDM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XDM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS XD-ST1.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XD-ST1 PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-DATA-MISMATCH.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S23XDS"
           DISPLAY "AFTER THE FIRST CALL"
           CALL "S23XDT"
           DISPLAY "AFTER THE SECOND CALL"
           STOP RUN.
       END PROGRAM S23XDM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XDS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XDM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS XD-ST1.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XD-ST1 PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23XDS"
           GOBACK.
       END PROGRAM S23XDS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23XDT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23XDM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS XD-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XD-ST2 PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23XDT"
           GOBACK.
       END PROGRAM S23XDT.
