      *>--- conformance-case
      *> id: SR-8_3_2_2-p12
      *> rules: [SR-8.3.2.2-p12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_3_2_2-p12-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 p12: the literal of an AS phrase is the externalized
      *> name and is not a data-name of the program; referencing it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTREFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM IS EXTERNAL AS "SHARED-ITEM" PIC X(5).
       PROCEDURE DIVISION.
<<         MOVE "HELLO" TO SHARED-ITEM
           DISPLAY WS-ITEM
           STOP RUN.
