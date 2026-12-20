      *>--- conformance-case
      *> id: 1985-GR-XIV_2_2_4-6
      *> rules: [1985-GR-XIV.2.2.4-6]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.4 GR6: "Whenever a program is scheduled by the
      *> message control system (MCS) to process a message, that
      *> program establishes a run unit and the symbolic names of the
      *> queue structure that demanded this activity will be placed in
      *> the data items referenced by data-name-1 through data-name-4
      *> of the CD associated with the INITIAL clause as applicable.
      *> In all other cases, the contents of the data items referenced
      *> by data-name-1 through data-name-4 of the CD associated with
      *> the INITIAL clause are initialized to spaces." This program
      *> is run as an ordinary run unit, not scheduled by the MCS, so
      *> the "all other cases" arm holds: the four queue names are
      *> spaces before the first Procedure Division statement, which
      *> reads them ("The symbolic names are inserted or the
      *> initialization to spaces is completed prior to the execution
      *> of the first Procedure Division statement."), whatever the
      *> VALUE clauses of the record hold. The message date is not
      *> among the data items GR6 initializes, so it is neither set
      *> nor shown.
      *> The program executes no message statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR6.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INITIAL INPUT.
       01  CDIN-REC.
           02  CD-Q    PIC X(12) VALUE "QUEUE".
           02  CD-S1   PIC X(12) VALUE "SUB1".
           02  CD-S2   PIC X(12) VALUE "SUB2".
           02  CD-S3   PIC X(12) VALUE "SUB3".
           02  CD-DATE PIC 9(6)  VALUE 123456.
           02  FILLER  PIC X(33).
       PROCEDURE DIVISION.
       P1.
           IF CD-Q = SPACES AND CD-S1 = SPACES
              AND CD-S2 = SPACES AND CD-S3 = SPACES
               DISPLAY "QUEUE NAMES SPACES"
           ELSE
               DISPLAY "QUEUE NAMES NOT SPACES".
           STOP RUN.
