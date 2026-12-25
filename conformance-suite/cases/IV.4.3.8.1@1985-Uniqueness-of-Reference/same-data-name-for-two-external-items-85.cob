      *>--- conformance-case
      *> id: same-data-name-for-two-external-items-85
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: same-data-name-for-two-external-items-85-control
      *>---
      *> §1985:IV.4.3.8.1 p2: "the same data-name must not be used as
      *> the name of an external record and as the name of any other
      *> external data item". No statement refers to the name, so no
      *> rule of qualification is involved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDUP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X EXTERNAL.
       01 GRP-B EXTERNAL.
<<        05 REC-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
