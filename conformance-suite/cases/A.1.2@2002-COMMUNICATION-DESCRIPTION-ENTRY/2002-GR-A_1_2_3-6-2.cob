      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-6-2
      *> rules: [2002-GR-A.1.2.3-6, 1985-GR-XIV.2.2.4-6]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR6 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The MCS does not schedule the program, so the items named by
      *> the SYMBOLIC QUEUE and SUB-QUEUE clauses (12 characters each,
      *> GR2 a to d) hold spaces at the first statement. The record
      *> that redefines the area gives them other initial values: a
      *> compiler without GR6 displays QUEUE, SUB1, SUB2 and SUB3.
      *> The rule initializes those four items alone, of "the CD
      *> associated with the INITIAL clause" alone, so the date area
      *> of CDIN and the queue name of CDPL, which has no INITIAL
      *> clause, keep the values their records give them. Fails if
      *> the whole area, or every input CD, is set to spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDGR6.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS CDIN-Q
           SYMBOLIC SUB-QUEUE-1 IS CDIN-S1
           SYMBOLIC SUB-QUEUE-2 IS CDIN-S2
           SYMBOLIC SUB-QUEUE-3 IS CDIN-S3.
       01  CDIN-REC.
           02  CD-Q    PIC X(12) VALUE "QUEUE".
           02  CD-S1   PIC X(12) VALUE "SUB1".
           02  CD-S2   PIC X(12) VALUE "SUB2".
           02  CD-S3   PIC X(12) VALUE "SUB3".
           02  CD-DATE PIC X(6)  VALUE "123456".
           02  FILLER  PIC X(33).
       CD  CDPL FOR INPUT
           SYMBOLIC QUEUE IS CDPL-Q.
       01  CDPL-REC.
           02  PL-Q    PIC X(12) VALUE "PLAIN".
           02  FILLER  PIC X(75).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "[" CDIN-Q "]".
           DISPLAY "[" CDIN-S1 "]".
           DISPLAY "[" CDIN-S2 "]".
           DISPLAY "[" CDIN-S3 "]".
           DISPLAY "[" CD-DATE "]".
           DISPLAY "[" CDPL-Q "]".
           STOP RUN.
