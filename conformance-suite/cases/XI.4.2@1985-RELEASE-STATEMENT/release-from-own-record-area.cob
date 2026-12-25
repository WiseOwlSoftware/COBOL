      *>--- conformance-case
      *> id: release-from-own-record-area
      *> rules: [2002-SR-14.8.30.2-2, 1985-SR-XI.4.2.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: release-from-own-record-area-control
      *>---
      *> §1985:XI.4.2.3 SR3, §2002:14.8.30.2 SR2: not the same storage area.
      *> R2 is the second record description entry of the file, so it
      *> has the storage area of the first under another name. A
      *> compiler that compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLSAME.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
           05 SV PIC XX.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 WS PIC X(6) VALUE "ABCDEF".
       01 WN PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       F1.
           MOVE ZERO TO SK.
<<         RELEASE SR FROM R2.
       DRAIN SECTION.
       D1.
           CONTINUE.
