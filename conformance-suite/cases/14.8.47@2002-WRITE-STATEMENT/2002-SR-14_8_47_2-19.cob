      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-19
      *> rules: [2002-SR-14.8.47.2-2, 2002-SR-14.8.47.2-18,
      *>    2002-SR-14.8.47.2-19, 2002-FMT-14.8.47.1]
      *> accept: [2002]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR2: "If the organization of the write file
      *> is sequential, format 1 shall be specified": the WRITEs of
      *> the sequential file have format 1's ADVANCING and
      *> END-OF-PAGE phrases. SR18: with an END-OF-PAGE or NOT
      *> END-OF-PAGE phrase "the LINAGE clause shall be specified in
      *> the file description entry associated with the write file".
      *> SR19: "The words END-OF-PAGE and EOP are equivalent": two
      *> files of one description get the same WRITEs, the one with
      *> END-OF-PAGE, the other with EOP. One line down a page body
      *> of 5 is no end of page; 9 lines more do not fit "within the
      *> current page body" (§2002:14.8.47.3 GR22).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WREOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "wreop1.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT P2 ASSIGN TO "wreop2.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD P1 LINAGE IS 5 LINES.
       01 P1-R PIC X(4).
       FD P2 LINAGE IS 5 LINES.
       01 P2-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P1 P2
           MOVE "LINE" TO P1-R
           MOVE "LINE" TO P2-R
           WRITE P1-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "P1 END OF PAGE"
               NOT AT END-OF-PAGE DISPLAY "P1 NOT END OF PAGE"
           END-WRITE
           WRITE P2-R AFTER ADVANCING 1 LINE
               AT EOP DISPLAY "P2 END OF PAGE"
               NOT AT EOP DISPLAY "P2 NOT END OF PAGE"
           END-WRITE
           WRITE P1-R AFTER ADVANCING 9 LINES
               AT END-OF-PAGE DISPLAY "P1 END OF PAGE"
               NOT AT END-OF-PAGE DISPLAY "P1 NOT END OF PAGE"
           END-WRITE
           WRITE P2-R AFTER ADVANCING 9 LINES
               AT EOP DISPLAY "P2 END OF PAGE"
               NOT AT EOP DISPLAY "P2 NOT END OF PAGE"
           END-WRITE
           WRITE P1-R AFTER ADVANCING 1 LINE
               END-OF-PAGE DISPLAY "P1 END OF PAGE"
               NOT END-OF-PAGE DISPLAY "P1 NOT END OF PAGE"
           END-WRITE
           WRITE P1-R AFTER ADVANCING 9 LINES
               END-OF-PAGE DISPLAY "P1 END OF PAGE"
               NOT END-OF-PAGE DISPLAY "P1 NOT END OF PAGE"
           END-WRITE
           CLOSE P1 P2
           STOP RUN.
