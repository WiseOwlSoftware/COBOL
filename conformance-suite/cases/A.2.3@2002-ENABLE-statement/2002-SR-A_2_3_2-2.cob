      *>--- conformance-case
      *> id: 2002-SR-A_2_3_2-2
      *> rules: [2002-SR-A.2.3.2-2, 2002-FMT-A.2.3.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.2 SR2: "Cd-name-1 shall reference an input-output
      *> CD when the I-O TERMINAL phrase is specified." The legal side:
      *> ENABLE I-O TERMINAL of an input-output CD is accepted. The
      *> statement is not executed, since a terminal is the
      *> implementor's to define. A compiler that refuses it fails. The
      *> test 2002-SR-A_2_3_2-2-2 holds the refusal of an input CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENBLIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD IO-CD FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ENABLE I-O TERMINAL IO-CD
               DISPLAY "ENABLED"
           ELSE
               DISPLAY "ENABLE I-O SKIPPED"
           END-IF
           STOP RUN.
