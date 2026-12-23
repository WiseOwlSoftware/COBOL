      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-null-argument
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-PTR-NULL. The length and the address of a based item at
      *>   NULL refer to no storage and are available. As an argument of
      *>   CALL the item is referenced, so the run unit ends, and NOT
      *>   REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(4) BASED.
       01 L PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (B) TO L.
           DISPLAY "LENGTH " L.
           IF ADDRESS OF B = NULL DISPLAY "NULL".
           CALL "D14A63C8" USING B.
           DISPLAY "NOT REACHED".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63C8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION USING A.
       S-P.
           DISPLAY "NOT REACHED".
           GOBACK.
       END PROGRAM D14A63C8.
       END PROGRAM D14A63B8.
