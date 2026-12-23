      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-end-program-ptr-null
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-PROGRAM-PTR-NULL  the last CALL has no ON EXCEPTION phrase.
      *> Before it the phrase is executed for EC-PROGRAM-NOT-FOUND,
      *> EC-PROGRAM-PTR-NULL and EC-PROGRAM-RECURSIVE-CALL, checking
      *>     off.
      *> The run unit ends, so NOT REACHED is never displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 NM PIC X(8) VALUE "D14A163Z".
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO NULL
           CALL NM
               ON EXCEPTION DISPLAY "NOT-FOUND PHRASE"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           CALL PP
               ON EXCEPTION DISPLAY "PTR-NULL PHRASE"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           CALL "D14A163OS"
           DISPLAY "BEFORE"
           CALL PP
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A163O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163OS.
       PROCEDURE DIVISION.
           CALL "D14A163O"
               ON EXCEPTION DISPLAY "RECURSIVE PHRASE"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           GOBACK.
       END PROGRAM D14A163OS.
