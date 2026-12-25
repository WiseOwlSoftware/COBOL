      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-28-value
      *> rules: [2002-GR-A.1.2.3-28]
      *> accept: [2002]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> §2002:A.1.2.3 GR28 and the sentence that follows it: in a program
      *> the MCS did not schedule, data-name-3 of the INITIAL CD is
      *> initialized to spaces before the first statement, whatever VALUE the
      *> record description gives it. The rule names no other item: IO-DATE
      *> has the value of its VALUE clause (§2002:13.16.61.3 GR4). Fails if
      *> the whole record area is filled with spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6CD28.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  IOCD FOR INITIAL I-O.
       01  IOCD-REC.
           02  IO-DATE PIC 9(6)  VALUE 123456.
           02  IO-TIME PIC 9(8)  VALUE 12345678.
           02  IO-TERM PIC X(12) VALUE "TERMINAL".
           02  FILLER  PIC X(7).
       PROCEDURE DIVISION.
       P1.
           IF IO-TERM = SPACES
               DISPLAY "TERMINAL SPACES"
           ELSE
               DISPLAY "TERMINAL NOT SPACES".
           IF IO-DATE = 123456
               DISPLAY "DATE KEPT"
           ELSE
               DISPLAY "DATE NOT KEPT".
           STOP RUN.
