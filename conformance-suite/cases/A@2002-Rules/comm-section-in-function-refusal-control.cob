      *>--- conformance-case
      *> id: comm-section-in-function-refusal-control
      *> rules: [2002-SR-A-p3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a communication section in a function
      *> definition (§2002:A, "the communications facility may be used
      *> only in a program definition"): the same unit as a program
      *> definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4APF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4APF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4APFF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
<<     COMMUNICATION SECTION.
       CD CIN FOR INPUT.
       01 R1 PIC X(87).
       PROCEDURE DIVISION RETURNING RES.
       P1.
           MOVE "A" TO RES.
       END PROGRAM C4APFF.
