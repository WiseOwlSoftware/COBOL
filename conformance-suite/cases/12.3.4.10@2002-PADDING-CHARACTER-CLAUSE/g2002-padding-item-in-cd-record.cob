      *>--- conformance-case
      *> id: g2002-padding-item-in-cd-record
      *> rules: [2002-SR-12.3.4.10.2-3, 1985-SR-VII.2.7.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g2002-padding-item-in-cd-record-control
      *> requires: [communication-facility-removed-2014,
      *>    padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR3 - "defined in the working-storage,
      *> local-storage, or linkage section": PAD-C is defined in the
      *> communication section. The PADDING CHARACTER clause is obsolete
      *> at 2002, so the control marks its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTESTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT.DAT"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-C.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC XX VALUE "**".
       01  PAD-ONE PIC X VALUE "*".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 PAD-C    PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
