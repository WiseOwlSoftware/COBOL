      *>--- conformance-case
      *> id: validate-status-table-not-of-the-maximum
      *> rules: [SR-13.18.62.3-7, 2002-SR-13.16.60.2-6,
      *>    2014-SR-13.18.62.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validate-status-table-not-of-the-maximum-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7b: the numbers of occurrences of the
      *> subject and of identifier-2 "shall be equal", and for a table
      *> with a DEPENDING phrase "the maximum integer of the TO phrase
      *> is used". IN-X occurs 1 to 3 times, the status table only
      *> twice. In the control it occurs 3 times.
      *> §2014:13.18.62.2 SR7 and §2002:13.16.60.2 SR6 are the same.
      *> Fails if the numbers are not compared because IN-X has a
      *> DEPENDING phrase, and the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 3.
       01  IN-REC.
           05  IN-X PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON CNT.
       01  ERR-TAB.
<<         05 ERR-T PIC X OCCURS 2 VAL-STATUS "E" WHEN ERROR FOR IN-X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO IN-REC.
           VALIDATE IN-REC.
           DISPLAY "OK".
           STOP RUN.
