      *>--- conformance-case
      *> id: g2-generate-contained-report-global-fd
      *> rules: [2002-SR-14.8.15.2-4, 2002-GR-14.8.15.3-4,
      *>    2014-SR-14.9.15.2-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.2 SR4 - "If report-name-1 is defined in a
      *>   containing program, the file description entry associated
      *>   with report-name-1 shall contain a GLOBAL clause." The FD RPT
      *>   is GLOBAL (and R-1 IS GLOBAL so the name is visible), so the
      *>   contained G2GEN04B may write GENERATE R-1.
      *> DERIVATION. GENERATE R-1 is the first GENERATE after INITIATE:
      *>   §2002:14.8.15.3 GR4c prints the FINAL control heading [CHF];
      *>   GR2 and GR4d ("The specified detail is printed, unless
      *>   summary reporting is specified") print no detail (no "DE"),
      *>   since GENERATE R-1 is summary reporting. TERMINATE after
      *>   one GENERATE
      *>   prints the control footings (§2002:14.8.42.3 GR3b) [CFF].
      *>   Each is shown by a USE GLOBAL BEFORE REPORTING procedure of
      *>   the containing program (GLOBAL makes it apply to the GENERATE
      *>   in the contained program); the report file is not read back
      *>   (its record structure is the implementor's).
      *> CAN FAIL: a refused GENERATE fails the compile; a GENERATE that
      *>   did not run leaves TERMINATE printing nothing (§2002:14.8.42.3
      *>   GR2), so neither [CHF] nor [CFF]; a detail printed adds [DE].
      *>   The refused side is g2-generate-contained-report-local-fd.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GEN04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "G2GEN04.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 IS GLOBAL CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  CHF-G TYPE CH FINAL LINE PLUS 1.
           02 COLUMN 1 PIC X(3) VALUE "CHF".
       01  DET-1 TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X(2) VALUE "DE".
       01  CFF-G TYPE CF FINAL LINE PLUS 1.
           02 COLUMN 1 PIC X(3) VALUE "CFF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CHF SECTION.
           USE GLOBAL BEFORE REPORTING CHF-G.
       D-CHF-P.
           DISPLAY "CHF".
       D-CFF SECTION.
           USE GLOBAL BEFORE REPORTING CFF-G.
       D-CFF-P.
           DISPLAY "CFF".
       END DECLARATIVES.
       A-SEC SECTION.
       A-MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           CALL "G2GEN04B".
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GEN04B.
       PROCEDURE DIVISION.
       B-MAIN.
           DISPLAY "IN G2GEN04B".
           GENERATE R-1.
           EXIT PROGRAM.
       END PROGRAM G2GEN04B.
       END PROGRAM G2GEN04.
