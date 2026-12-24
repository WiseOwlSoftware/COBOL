      *>--- conformance-case
      *> id: 2002-FMT-A_2_3_1-legal
      *> rules: [2002-FMT-A.2.3.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.1: the form ENABLE OUTPUT cd-name-1. The statement
      *> stands under a condition that is false, so the program needs
      *> no message control system: it shows that the form is accepted,
      *> and not what the statement does.
      *> A compiler that refuses the form does not compile the program.
      *> The INPUT, TERMINAL and I-O TERMINAL forms are not in it. The
      *> communication facility is an optional one (§2002:A), hence the
      *> name in requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENABTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ENABLE OUTPUT CD-OUT
           END-IF
           DISPLAY "ENABLE OUTPUT ACCEPTED"
           STOP RUN.
