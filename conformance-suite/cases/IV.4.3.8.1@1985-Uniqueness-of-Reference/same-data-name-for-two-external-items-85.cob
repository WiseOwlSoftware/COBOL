      *>--- conformance-case
      *> id: same-data-name-for-two-external-items-85
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: same-data-name-for-two-external-items-85-control
      *>---
      *> §1985:IV.4.3.8.1 p2: "the same data-name must not be used as
      *> the name of an external record and as the name of any other
      *> external data item described in any program contained within or
      *> containing the program which describes that external data
      *> record". REC-A is an external record of the outer program, and
      *> the marked line gives its name to an item of an external record
      *> of the contained one. No statement refers to the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTOUT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "EXTIN85".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTIN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-B EXTERNAL.
<<        05 REC-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM EXTIN85.
       END PROGRAM EXTOUT85.
