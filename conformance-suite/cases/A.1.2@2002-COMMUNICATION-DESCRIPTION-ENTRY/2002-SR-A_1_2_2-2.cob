      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-2
      *> rules: [2002-SR-A.1.2.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR2: "Within a single program, the INITIAL
      *> clause may be specified in only one CD entry. The INITIAL
      *> clause shall not be used in a program that specifies the USING
      *> phrase of the procedure division header." The legal side: one
      *> entry of a program without a USING phrase has the INITIAL
      *> clause. A compiler that refuses it fails. The test
      *> 2002-SR-A_1_2_2-2-2 holds the refusal of the clause in a
      *> program with a USING phrase, and 2002-SR-A_1_2_2-2-3 that of
      *> two entries with the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDPROG.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS CD-QUEUE
           STATUS KEY IS CD-STATUS.
       PROCEDURE DIVISION.
           DISPLAY "ONE INITIAL CD OK"
           STOP RUN.
       END PROGRAM CDPROG.
