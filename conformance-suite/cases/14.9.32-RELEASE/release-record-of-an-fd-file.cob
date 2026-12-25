      *>--- conformance-case
      *> id: release-record-of-an-fd-file
      *> rules: [1985-SR-XI.4.2.3-1, 2002-SR-14.8.30.2-1,
      *>    2014-SR-14.9.30.2-1, SR-14.9.32.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: release-record-of-an-fd-file-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.32.3 SR1 (§1985:XI.4.2.3 SR1, §2002:14.8.30.2 SR1,
      *> §2014:14.9.30.2 SR1): "Record-name-1 shall be the name of a
      *> logical record in a sort-merge file description entry". FR is
      *> a record of the FD entry of F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLSFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "rlsfd.srt".
           SELECT F ASSIGN TO "rlsfd.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9(4).
       FD  F.
       01  FR PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       FEED-PARA.
           MOVE 12 TO SR FR.
<<         RELEASE FR.
       DRAIN SECTION.
       DRAIN-PARA.
           RETURN SW AT END DISPLAY "NO RECORD".
           IF SR = 12 DISPLAY "RELEASED".
