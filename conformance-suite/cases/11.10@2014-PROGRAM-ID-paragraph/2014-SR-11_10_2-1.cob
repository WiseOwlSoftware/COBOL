      *>--- conformance-case
      *> id: 2014-SR-11_10_2-1
      *> rules: [2014-SR-11.10.2-1, SR-11.10.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.10.3 SR1 (§2014:11.10.2 SR1): "Literal-1 shall be an
      *> alphanumeric literal or a national literal and shall be neither
      *> a figurative constant nor a zero-length literal." Literal-1 is
      *> national here, and the program is called by the same national
      *> literal. Fails if the literal is refused or if the name does not
      *> reach the program (MISSED).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NMAIN.
       PROCEDURE DIVISION.
           CALL N"S19NEXT"
               ON EXCEPTION DISPLAY "MISSED"
           END-CALL
           STOP RUN.
       END PROGRAM S19NMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NSUB AS N"S19NEXT".
       PROCEDURE DIVISION.
           DISPLAY "REACHED BY NATIONAL LITERAL"
           GOBACK.
       END PROGRAM S19NSUB.
