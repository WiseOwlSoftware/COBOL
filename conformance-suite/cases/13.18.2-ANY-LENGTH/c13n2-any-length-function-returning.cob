      *>--- conformance-case
      *> id: c13n2-any-length-function-returning
      *> rules: [SR-13.18.2.3-4, 2014-SR-13.18.2.2-4,
      *>    2002-SR-13.16.2.2-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the data
      *>     description entry of L-R, which has the ANY LENGTH clause and
      *>     is the returning item of a function, and the procedure
      *>     division header, which names L-R after RETURNING and not as a
      *>     BY REFERENCE formal parameter"}
      *> control: c13n2-any-length-function-returning-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR4: "If the source element containing the ANY
      *> LENGTH clause is a function, the subject of the entry shall be
      *> referenced in its procedure division header as a formal parameter
      *> with the BY REFERENCE phrase." (§2002:13.16.2.2 SR3 and
      *> §2014:13.18.2.2 SR4 say the same.)
      *> The subject L-R is the returning item of a function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2AF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
<<     01 L-R PIC X ANY LENGTH.
<<     PROCEDURE DIVISION USING L RETURNING L-R.
       F-MAIN.
           MOVE L TO L-R
           GOBACK.
       END FUNCTION C13N2AF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2AF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2AF(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM C13N2AM.
