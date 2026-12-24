      *>--- conformance-case
      *> id: validate-status-table-not-of-the-maximum
      *> rules: [SR-13.18.62.3-7, 2002-SR-13.16.60.2-6,
      *>    2014-SR-13.18.62.2-7]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7b: the numbers of occurrences of the
      *> subject and of identifier-2 "shall be equal", and for a table
      *> with a DEPENDING phrase "the maximum integer of the TO phrase
      *> is used". IN-X occurs 1 to 3 times, the status table only
      *> twice. The same program with a table of 3 is legal
      *> (validate_status_table_of_the_maximum).
      *> §2014:13.18.62.2 SR7 and §2002:13.16.60.2 SR6 are the same.
      *> Fails if the entry is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 3.
       01  IN-REC.
           05  IN-X PIC 9 OCCURS 1 TO 3 TIMES DEPENDING ON CNT.
       01  ERR-TAB.
           05  ERR-T PIC X OCCURS 2 TIMES
               VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR IN-X
               VALIDATE-STATUS IS "N" WHEN NO ERROR
               ON FORMAT FOR IN-X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1A3" TO IN-REC.
           VALIDATE IN-REC.
           DISPLAY "[" ERR-TAB "]".
           STOP RUN.
