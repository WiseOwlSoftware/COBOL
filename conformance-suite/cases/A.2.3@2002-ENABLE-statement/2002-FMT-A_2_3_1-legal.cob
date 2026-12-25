      *>--- conformance-case
      *> id: 2002-FMT-A_2_3_1-legal
      *> rules: [2002-FMT-A.2.3.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.3.1: the forms ENABLE OUTPUT cd-name-1 and ENABLE I-O
      *> TERMINAL cd-name-1. The statements stand under a condition that
      *> is false, so the program needs no message control system: it
      *> shows that the forms are accepted, and not what they do.
      *> A compiler that refuses a form does not compile the program.
      *> The INPUT and INPUT TERMINAL forms are not in it. The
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
       CD CD-IO FOR I-O
           SYMBOLIC TERMINAL IS IO-TERM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ENABLE OUTPUT CD-OUT
               ENABLE I-O TERMINAL CD-IO
           END-IF
           DISPLAY "ENABLE FORMS ACCEPTED"
           STOP RUN.
