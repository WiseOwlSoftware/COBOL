      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p7-2
      *> rules: [2002-SR-8.4.5-p7]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_4_5-p7-2-control
      *>---
      *> §2002:8.4.5 p7: "A cd-name (obsolete element) may be referenced
      *> only by statements and entries in the source element that
      *> contains the communication section in which it is declared".
      *> CDX is declared in the containing program, and the marked line
      *> stands in the contained one, which declares CDY. The control
      *> marks the same place, because the statement is an obsolete
      *> element there too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT.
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
<<             ACCEPT CDX MESSAGE COUNT
           END-IF.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM CDINP.
       END PROGRAM CDOUT.
