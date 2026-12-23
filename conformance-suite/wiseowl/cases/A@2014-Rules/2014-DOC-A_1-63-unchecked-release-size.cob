      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-release-size
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SORT-MERGE-RELEASE, RECORD IS VARYING FROM 2 TO 4. The
      *>   record is released with the size of the DEPENDING ON item: 0
      *>   releases no character, 1 the first, and 9 the whole record
      *>   filled with spaces to 9 characters. RETURN gives the item the
      *>   size released.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "d14a63a9.dat".
       DATA DIVISION.
       FILE SECTION.
       SD S1 RECORD IS VARYING FROM 2 TO 4 DEPENDING ON L2.
       01 R1.
          05 K1 PIC XX.
          05 FILLER PIC XX.
       WORKING-STORAGE SECTION.
       01 L2 PIC 9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT S1 ON ASCENDING KEY K1
               INPUT PROCEDURE IS I-S OUTPUT PROCEDURE IS O-S.
           STOP RUN.
       I-S SECTION.
       I-P.
           MOVE 1 TO L2.
           MOVE "ABCD" TO R1.
           RELEASE R1.
           MOVE 0 TO L2.
           MOVE "BBCD" TO R1.
           RELEASE R1.
           MOVE 9 TO L2.
           MOVE "CBCD" TO R1.
           RELEASE R1.
       O-S SECTION.
       O-P.
           PERFORM 4 TIMES
               RETURN S1 AT END DISPLAY "END"
                   NOT AT END DISPLAY "[" R1 "] " L2
               END-RETURN
           END-PERFORM.
