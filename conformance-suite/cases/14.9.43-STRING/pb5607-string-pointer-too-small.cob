      *>--- conformance-case
      *> id: pb5607-string-pointer-too-small
      *> rules: [SR-14.9.43.3-7, 2014-SR-14.9.39.2-7,
      *>    2002-SR-14.8.39.2-6, 1985-SR-VI.6.25.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb5607-string-pointer-too-small-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.43.3 SR7 (X3.23-1985 VI 6.25.3 SR5 is the same rule):
      *> "Identifier-4 shall be described as an elementary numeric
      *> integer data item of sufficient size to contain a value equal to
      *> 1 plus the size of the data item referenced by identifier-3."
      *> R is 9 characters long, so identifier-4 has to hold 10; P1 is
      *> PIC 9 and holds at most 9, the size without the 1. Refused at bind (COBOL1651); it was
      *> accepted and the pointer truncated on store (kb/Work PB5607).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(12) VALUE "ABCDEFGHIJKL".
       01 R PIC X(9).
       01 P1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO R
<<         STRING S1 DELIMITED BY SIZE INTO R WITH POINTER P1
             ON OVERFLOW DISPLAY "OVF"
             NOT ON OVERFLOW DISPLAY "NO-OVF" END-STRING.
           DISPLAY "[" R "]".
           STOP RUN.
