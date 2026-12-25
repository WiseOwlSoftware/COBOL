      *>--- conformance-case
      *> id: 2002-SR-A-p3
      *> rules: [2002-SR-A-p3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: comm-section-in-function-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A: "The communications facility may be used only in a
      *> program definition." The marked section stands in a function
      *> definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4APFT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4APFT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C4APFTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X.
<<     COMMUNICATION SECTION.
       CD CIN FOR INPUT.
       01 R1 PIC X(87).
       PROCEDURE DIVISION RETURNING RES.
       P1.
           MOVE "A" TO RES.
       END FUNCTION C4APFTF.
