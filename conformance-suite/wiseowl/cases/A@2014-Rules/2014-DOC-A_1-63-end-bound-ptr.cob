      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-bound-ptr
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-PTR  the storage of the based item was freed.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 B PIC X(5) BASED.
       01 W PIC X(5) VALUE "WWWWW".
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE 5 CHARACTERS RETURNING P
           SET Q TO P
           FREE P
           SET ADDRESS OF B TO Q
           DISPLAY "BEFORE"
           MOVE B TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
