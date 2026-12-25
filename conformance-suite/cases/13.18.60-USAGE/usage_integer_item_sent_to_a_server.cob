      *>--- conformance-case
      *> id: usage_integer_item_sent_to_a_server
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
      *> The control of usage-index-sent-to-a-server: the same program
      *> with the violation removed (the sending item is an integer
      *> item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C223.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG.
       01 IX PIC 9(4) VALUE 1.
       01 GO-NOW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
               SEND TO "NOSUCHSERVER" FROM IX RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE"
           STOP RUN.
