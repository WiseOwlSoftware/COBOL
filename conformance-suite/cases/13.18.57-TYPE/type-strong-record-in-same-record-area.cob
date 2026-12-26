      *>--- conformance-case
      *> id: type-strong-record-in-same-record-area
      *> rules: [SR-13.18.57.3-4, 2014-SR-13.18.57.2-4,
      *>    2002-SR-13.16.55.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "R2, of a
      *>    strong type, and the SAME RECORD AREA clause, by which R1
      *>    redefines it"}
      *> control: type-strong-record-in-same-record-area-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR4: "If type-name-1 is described with the
      *> STRONG phrase, the subject of the entry shall not be
      *> implicitly or explicitly redefined in whole or in part."
      *> §2023:12.4.6.4.4 GR2: the shared record area "is equivalent to
      *> an implicit redefinition of the area". F1 and F2 have one
      *> record each and share the area.
      *> Fails if only the records of one file are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSTRSRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TYSTRSRA1.DAT".
           SELECT F2 ASSIGN TO "TYSTRSRA2.DAT".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
<<     01  R2 TYPE ST.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05  ST-A PIC X(2).
           05  ST-B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
