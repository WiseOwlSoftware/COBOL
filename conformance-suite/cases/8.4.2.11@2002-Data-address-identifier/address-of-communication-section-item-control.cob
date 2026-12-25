      *>--- conformance-case
      *> id: address-of-communication-section-item-control
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of address-of-communication-section-item: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRCOM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 W PIC X.
       COMMUNICATION SECTION.
       CD CDX FOR INPUT
           SYMBOLIC QUEUE IS X-QUEUE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO X-QUEUE.
           SET P TO ADDRESS OF W.
           DISPLAY "OK".
           STOP RUN.
