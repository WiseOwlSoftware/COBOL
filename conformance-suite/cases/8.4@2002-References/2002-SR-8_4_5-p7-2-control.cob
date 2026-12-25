      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p7-2-control
      *> rules: [2002-SR-8.4.5-p7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_4_5-p7-2: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT-C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDX FOR INPUT
           SYMBOLIC QUEUE IS X-QUEUE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO X-QUEUE.
           CALL "CDINP".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINP.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDY FOR INPUT
           SYMBOLIC QUEUE IS Y-QUEUE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO Y-QUEUE.
           IF Y-QUEUE = "Q"
<<             ACCEPT CDY MESSAGE COUNT
           END-IF.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM CDINP.
       END PROGRAM CDOUT-C.
