      *>--- conformance-case
      *> id: usage_alphanumeric_item_received_by_giving
      *> rules: [SR-13.18.60.3-10]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> The control of usage-index-received-by-giving: the same
      *> program with the violation removed (the receiving item is
      *> alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C228.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 LEN PIC 9(4).
       01 IX PIC X(8).
       01 GO-NOW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
               RECEIVE FROM T GIVING IX LEN
               END-RECEIVE
           END-IF
           DISPLAY "DONE"
           STOP RUN.
