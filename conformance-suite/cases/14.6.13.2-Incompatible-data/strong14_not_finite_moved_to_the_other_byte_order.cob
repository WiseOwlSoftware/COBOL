      *>--- conformance-case
      *> id: strong14_not_finite_moved_to_the_other_byte_order
      *> rules: [GR-14.6.13.2-3, 2014-GR-14.6.12.2-3,
      *>    GR-14.6.13.1.6-T13.22, 2014-GR-14.6.12.1.5-T14.18]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-18, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.2 rule 3: EC-DATA-NOT-FINITE is not set to exist
      *> when "the sending and receiving items in a MOVE statement are
      *> defined with the same standard floating-point usage
      *> specification, with the exception of endianness". L and R have
      *> the same usage and the two byte orders. Infinity moves from L
      *> to R and back without the condition and is still infinity. The
      *> MOVE to another usage raises it, which shows that the check is
      *> on. The last MOVE sends H, an item of the other standard
      *> floating-point usage, and raises it too. Fails if only the
      *> content of a FLOAT-BINARY-64 item is tested, or if the MOVE
      *> to the wider usage is taken for one of the same usage.
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NBO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
       01 R USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT.
       01 H USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
       D-1-P.
           DISPLAY "  EC-DATA-NOT-FINITE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET CONTENT OF L TO FLOAT-INFINITY
           MOVE 1 TO R
           DISPLAY "LEFT TO RIGHT"
           MOVE L TO R
           IF R IS FLOAT-INFINITY DISPLAY "  INFINITY" END-IF
           MOVE 1 TO L
           DISPLAY "RIGHT TO LEFT"
           MOVE R TO L
           IF L IS FLOAT-INFINITY DISPLAY "  INFINITY" END-IF
           DISPLAY "TO ANOTHER USAGE"
           MOVE L TO H
           SET CONTENT OF H TO FLOAT-INFINITY
           DISPLAY "FROM FLOAT-BINARY-32"
           MOVE H TO L
           DISPLAY "END"
           STOP RUN.
