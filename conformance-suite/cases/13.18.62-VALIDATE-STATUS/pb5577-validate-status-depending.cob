      *>--- conformance-case
      *> id: pb5577-validate-status-depending
      *> rules: [SR-13.18.62.3-3, 2014-SR-13.18.62.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR3: "The entry containing the VALIDATE-STATUS
      *> clause shall not contain or be subordinate to an OCCURS clause
      *> with the DEPENDING phrase." M is subordinate to MS, whose
      *> OCCURS clause has the DEPENDING phrase. (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 REC.
          05 T PIC 9 OCCURS 3.
       01 MSGS.
          05 MS OCCURS 1 TO 3 DEPENDING ON N.
             10 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
