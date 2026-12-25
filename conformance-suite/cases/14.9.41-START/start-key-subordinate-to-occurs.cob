      *>--- conformance-case
      *> id: start-key-subordinate-to-occurs
      *> rules: [SR-14.9.41.3-4, 2014-SR-14.9.37.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb354-start-occurs-operand-indexed-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR4: "Data-name-1 or record-key-name-1 shall
      *> not be subject to any OCCURS clauses." (§2014:14.9.37.2 SR4: it
      *> "shall not be subscripted".) IX-PART has no OCCURS clause of
      *> its own; the group it belongs to has one. Fails if an OCCURS
      *> clause is looked for in the entry of the item only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STKEYSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "stkeysub.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY.
             10 IX-GRP OCCURS 2 TIMES.
                15 IX-PART PIC X(3).
          05 IX-DATA PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
<<         START IXF KEY IS = IX-PART (1)
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.
