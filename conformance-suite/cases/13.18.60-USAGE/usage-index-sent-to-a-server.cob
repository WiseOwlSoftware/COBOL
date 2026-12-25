      *>--- conformance-case
      *> id: usage-index-sent-to-a-server
      *> rules: [SR-13.18.60.3-10]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: usage_integer_item_sent_to_a_server
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10: "An index data item may be referenced
      *> explicitly only in a SEARCH or SET statement, a relation
      *> condition, an intrinsic function argument, an inline method
      *> invocation argument, the USING phrase of a procedure division
      *> header, or the USING phrase of a CALL or INVOKE statement."
      *> IX is an index data item, and SEND names it: a place that the
      *> list of the rule does not hold. The statement is never
      *> executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XMS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG.
       01 IX USAGE INDEX.
       01 GO-NOW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF GO-NOW = "Y"
<<             SEND TO "NOSUCHSERVER" FROM IX RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE"
           STOP RUN.
