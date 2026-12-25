      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-1
      *> rules: [2002-SR-A.2.3.2-1, 2002-FMT-A.2.3.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.2 SR1: "Cd-name-1 shall reference an input CD when
      *> the INPUT phrase is specified." The legal side: ENABLE INPUT
      *> of an input CD is accepted. The statement is not executed,
      *> since a queue is the implementor's to define. A compiler that
      *> refuses it fails. The test 2002-SR-A_2_3_2-1-2 holds the
      *> refusal of an output CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG                  PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT.
       01 CD-IN-REC                PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ENABLE INPUT CD-IN
           END-IF
           DISPLAY "ENABLE INPUT WITH INPUT CD ACCEPTED"
           STOP RUN.
