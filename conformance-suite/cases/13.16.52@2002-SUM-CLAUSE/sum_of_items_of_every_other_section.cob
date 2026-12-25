      *>--- conformance-case
      *> id: sum_of_items_of_every_other_section
      *> rules: [2002-SR-13.16.52.2-5, 2014-SR-13.18.54.2-6,
      *>    SR-13.18.54.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.2 SR5: "If the addend is
      *> arithmetic-expression-1, any identifiers it contains may
      *> reference entries in any section of the data division other
      *> than the report section" (§2014:13.18.54.2 SR6 and
      *> §2023:13.18.54.3 SR6 likewise). The expression adds an item
      *> of the file section (not of the report file), one of the
      *> working-storage, one of the local-storage and one of the
      *> linkage section. Each GENERATE adds the expression to the sum
      *> counter: 5 + 40 + 300 + 2000 is 2345, then FA is 6 and 2346
      *> is added, so TOT is 4691 before TERMINATE.
      *> Fails if an item of one of the sections is refused, or is
      *> not in the sum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMSECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG PIC 9(4) VALUE 2000.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUMSECTS" USING ARG
           STOP RUN.
       END PROGRAM SUMSECT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMSECTS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMSECT.TXT".
           SELECT DAT-FILE ASSIGN TO "SUMSECT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  DAT-FILE.
       01  FA PIC 9(4).
       WORKING-STORAGE SECTION.
       01  WA PIC 9(4) VALUE 40.
       01  OUT-E PIC Z(4)9.
       LOCAL-STORAGE SECTION.
       01  LB PIC 9(4) VALUE 300.
       LINKAGE SECTION.
       01  LK PIC 9(4).
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(4) SOURCE WA.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  TOT COLUMN 1 PIC 9(5) SUM FA + WA + LB + LK.
       PROCEDURE DIVISION USING LK.
       MAIN-P.
           OPEN OUTPUT RPT-FILE DAT-FILE
           INITIATE RPT
           MOVE 5 TO FA
           GENERATE DET-LINE
           MOVE 6 TO FA
           GENERATE DET-LINE
           MOVE TOT TO OUT-E
           DISPLAY "TOT=" OUT-E
           TERMINATE RPT
           CLOSE RPT-FILE DAT-FILE
           GOBACK.
       END PROGRAM SUMSECTS.
