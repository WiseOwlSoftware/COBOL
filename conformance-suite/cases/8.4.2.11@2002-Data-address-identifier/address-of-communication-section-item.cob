      *>--- conformance-case
      *> id: address-of-communication-section-item
      *> rules: [2002-SR-8.4.2.11.2-1]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: address-of-communication-section-item-control
      *>---
      *> §2002:8.4.2.11.2 SR1: "Identifier-1 shall reference a data item
      *> defined in the file section, working-storage section,
      *> local-storage section, or linkage section." X-QUEUE is an item
      *> of the communication section, and other statements may refer to
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADRCOM.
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
<<         SET P TO ADDRESS OF X-QUEUE.
           DISPLAY "OK".
           STOP RUN.
