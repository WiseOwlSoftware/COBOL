      *>--- conformance-case
      *> id: send-numeric-function-format-1-85
      *> rules: [1985-SR-XIV.3.6.3-6, 2002-SR-A.2.6.2-7]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: send-numeric-function-format-1-85-control
      *> requires: [communication-facility-removed-2014, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR6: "If identifier-1 is a function-identifier,
      *> it must reference an alphanumeric function." The marked SEND
      *> statement is of format 1, without an indicator, and its
      *> identifier-1 is a numeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDFUNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND OUT-CD FROM FUNCTION LENGTH (MSG)
           END-IF
           DISPLAY "DONE".
           STOP RUN.
