      *>--- conformance-case
      *> id: strong14_ec_i_o_file_sharing_is_nonfatal
      *> rules: [GR-14.6.13.1.6-T13.52, 2014-GR-14.6.12.1.5-T14.38,
      *>    2002-GR-14.5.12.1.5-T14.28, 2002-GR-14.8.26.3-25, 2014-GR-14.9.26.3-25]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-I-O-FILE-SHARING | NF | I-O
      *> status "6x"". F1 holds the file with no sharing, so the OPEN
      *> of F2 gives a status that begins with 6. The procedure
      *> completes normally, without RESUME, and the statement after
      *> the OPEN runs because the condition is nonfatal: were it
      *> fatal, the run unit would end after USE.
       >>TURN EC-I-O-FILE-SHARING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FSH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S14FSH.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "S14FSH.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-FILE-SHARING.
       D-1-P.
           DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT SHARING WITH NO OTHER F1
           OPEN INPUT F2
           DISPLAY "AFTER THE OPEN " FS2 (1:1)
           CLOSE F1
           STOP RUN.
