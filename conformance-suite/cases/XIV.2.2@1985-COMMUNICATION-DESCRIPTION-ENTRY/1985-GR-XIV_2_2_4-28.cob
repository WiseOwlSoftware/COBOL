      *>--- conformance-case
      *> id: 1985-GR-XIV_2_2_4-28
      *> rules: [1985-GR-XIV.2.2.4-28]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.4 GR28: "Whenever a program is scheduled by the
      *> MCS to process a message, that program establishes a run unit
      *> and the symbolic name of the communication terminal that is
      *> the source of the message that invoked this program is placed
      *> in the data item referenced by data-name-3 of the
      *> input-output CD associated with the INITIAL clause as
      *> applicable." and "In all other cases, the content of the data
      *> item referenced by data-name-3 of the input-output CD
      *> associated with the INITIAL clause is initialized to spaces.
      *> The symbolic name is inserted, or the initialization to spaces
      *> is completed, prior to the execution of the first Procedure
      *> Division statement." This program is run as an ordinary run
      *> unit, not scheduled by the MCS, so the terminal name is
      *> spaces whatever the VALUE clause of the record holds. The
      *> message date and time are not the data item GR28 initializes,
      *> so they are neither set nor shown. The program executes no
      *> message statement.
      *> IOPL has no INITIAL clause, so GR28 does not name it: its
      *> terminal name keeps the value of its record. Fails if the
      *> name of every input-output CD is set to spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR28.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  IOCD FOR INITIAL I-O.
       01  IOCD-REC.
           02  IO-DATE PIC 9(6)  VALUE 123456.
           02  IO-TIME PIC 9(8)  VALUE 12345678.
           02  IO-TERM PIC X(12) VALUE "TERMINAL".
           02  FILLER  PIC X(7).
       CD  IOPL FOR I-O.
       01  IOPL-REC.
           02  FILLER  PIC X(14).
           02  PL-TERM PIC X(12) VALUE "PLAIN".
           02  FILLER  PIC X(7).
       PROCEDURE DIVISION.
       P1.
           IF IO-TERM = SPACES
               DISPLAY "TERMINAL SPACES"
           ELSE
               DISPLAY "TERMINAL NOT SPACES".
           DISPLAY "[" PL-TERM "]".
           STOP RUN.
