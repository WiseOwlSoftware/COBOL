      *>--- conformance-case
      *> id: allocate-item-subordinate-to-based-control
      *> rules: [SR-14.9.3.3-1, 2014-SR-14.9.3.2-1, 2002-SR-14.8.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of allocate-item-subordinate-to-based: the
      *> statement names R, whose entry has the BASED clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCSUB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R BASED.
          05 E PIC X(3).
          05 F PIC X(5).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE R RETURNING P.
           MOVE "HELLO" TO F.
           DISPLAY F.
           STOP RUN.
