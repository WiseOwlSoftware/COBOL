      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-17
      *> rules: [2002-SR-14.8.47.2-17, 2002-FMT-14.8.47.1]
      *> accept: [2002]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR17: "The phrases ADVANCING PAGE and
      *> END-OF-PAGE shall not both be specified in a single WRITE
      *> statement." The legal side: ADVANCING PAGE in one WRITE
      *> statement and END-OF-PAGE in another, for a file with a LINAGE
      *> clause, are accepted, and both statements are successful. A
      *> compiler that refuses either phrase alone fails. The tests
      *> pb5620-write-2002-order-advancing-page and
      *> pb6488-s2-write-page-eop-2002 hold the refusal of both in one
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "STATUS " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   CONTINUE
               NOT AT END-OF-PAGE
                   CONTINUE
           END-WRITE
           DISPLAY "STATUS " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "DONE"
           STOP RUN.
