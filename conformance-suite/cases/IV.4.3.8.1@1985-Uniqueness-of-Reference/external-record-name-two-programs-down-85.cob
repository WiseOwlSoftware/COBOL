      *>--- conformance-case
      *> id: external-record-name-two-programs-down-85
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> flag: {kind: syntax, at: [85], conflict: "the external
      *>    record REC-A of the outer program and the REC-A of the
      *>    external GRP-B two programs down have one name"}
      *> control: external-record-name-two-programs-down-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 p2: "the same data-name must not be used as
      *> the name of an external record and as the name of any other
      *> external data item described in any program contained within or
      *> containing the program which describes that external data
      *> record". The other item stands in a program contained
      *> indirectly: the outer program contains one that describes
      *> nothing, and that one contains the program of GRP-B. No
      *> statement refers to the name. A compiler that looks at the
      *> directly contained programs alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  REC-A PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "M609XB".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609XB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "M609XC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-B EXTERNAL.
<<         05  REC-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM M609XC.
       END PROGRAM M609XB.
       END PROGRAM M609XA.
