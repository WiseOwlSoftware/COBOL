      *>--- conformance-case
      *> id: return-into-own-record-area-control
      *> rules: [2002-SR-14.8.32.2-1, 1985-SR-XI.4.3.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> return-into-own-record-area:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSAME-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSAME.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
           05 SV PIC XX.
       01  R2 PIC X(6).
       WORKING-STORAGE SECTION.
       01 WS PIC X(6).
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
           CONTINUE.
       DRAIN SECTION.
       D1.
           RETURN SW INTO WS AT END CONTINUE END-RETURN.
