      *>--- conformance-case
      *> id: external-record-name-in-an-outer-program-85
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> flag: {kind: syntax, at: [85], conflict: "the REC-B of
      *>    the external GRP-A and the external record REC-B of
      *>    the contained program have one name"}
      *> control: external-record-name-in-an-outer-program-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 p2: "the same data-name must not be used as
      *> the name of an external record and as the name of any other
      *> external data item described in any program contained within or
      *> containing the program which describes that external data
      *> record". REC-B is an external record of the contained program,
      *> and an item of an external record of the program that contains
      *> it. No statement refers to the name. The twin of
      *> same-data-name-for-two-external-items-85, with the two
      *> descriptions exchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCNO85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A EXTERNAL.
<<        05 REC-B PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "EXTCNI85".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCNI85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 REC-B PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM EXTCNI85.
       END PROGRAM EXTCNO85.
