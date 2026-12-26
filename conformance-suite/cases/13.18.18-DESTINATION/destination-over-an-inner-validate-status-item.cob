      *>--- conformance-case
      *> id: destination-over-an-inner-validate-status-item
      *> rules: [SR-13.18.18.3-2, 2014-SR-13.18.18.2-2,
      *>    2002-SR-13.16.17.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination-over-an-inner-validate-status-item-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR2 (§2014:13.18.18.2 SR2, §2002:13.16.17.2
      *> SR2): "The data description entry for the data item referenced
      *> by identifier-1 or any data item subordinate to identifier-1
      *> shall not contain a VALIDATE-STATUS clause."
      *> M, which has the clause, is in the group OUT-H of OUT-G, two
      *> levels below identifier-1. A compiler that looks only at the
      *> entries directly below identifier-1 accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DV2LV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9 VALUE 1 DESTINATION
<<            OUT-G.
       01 OUT-G.
          05 OUT-A PIC 9.
          05 OUT-H.
             10 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
