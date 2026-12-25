      *>--- conformance-case
      *> id: relative-key-in-the-second-record
      *> rules: [SR-12.4.5.13.3-3, 2014-SR-12.4.4.12.2-3,
      *>    2002-SR-12.3.4.13.2-3, 1985-SR-VIII.2.4.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: relative-key-in-the-second-record-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.13.3 SR3 (§2014:12.4.4.12.2 SR3,
      *> §2002:12.3.4.13.2 SR3): "Data-name-1 shall not be defined in a
      *> record description entry subordinate to the associated
      *> file-name." §1985:VIII.2.4.3 SR3: "Data-name-1 must not be
      *> defined in a record description entry associated with that
      *> file-name." F-RK is an item of the second record description
      *> entry of F.
      *> Fails if only the first record description entry of the file
      *> is searched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKREC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rkrec2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
<<             RELATIVE KEY IS F-RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(8).
       01  F-REC-2.
           05  F-RK PIC 9(4).
           05  FILLER PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
