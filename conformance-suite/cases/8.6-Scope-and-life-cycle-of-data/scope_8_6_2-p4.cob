      *>--- conformance-case
      *> id: scope_8_6_2-p4
      *> rules: [GR-8.6.3-p8, GR-8.6.3-p1, GR-8.6.3-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.2 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
      *> The external file connector XF is the same one in both
      *> programs, so its record and the item XV of it are external: the
      *> value INNERPX3 stores is there for OUTERPX3. The file IF1 is
      *> internal, so each program has a connector and a record area of
      *> its own, and AAA stays. "The record area is made accessible to
      *> the runtime element at the completion of a successfully
      *> executed OPEN statement" (9.1.2), so the files are open; the
      *> two IF1 are two physical files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR.
           05  XV PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1 XF
           MOVE "AAA" TO IR
           MOVE "AAA" TO XV
           CALL "INNERPX3"
           DISPLAY IR
           DISPLAY XV
           CLOSE IF1 XF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT2".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR.
           05  XV PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IF1
           MOVE "BBB" TO IR
           MOVE "BBB" TO XV
           CLOSE IF1
           GOBACK.
       END PROGRAM INNERPX3.
       END PROGRAM OUTERPX3.
