      *>--- conformance-case
      *> id: pb8412-floating-debugging-on-fixed-indicator-removed
      *> rules: []
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8412. §2002:6.1.2.1 SR8: "A floating debugging
      *> indicator shall not be specified on a line that contains a fixed
      *> debugging indicator or a fixed continuation indicator". From
      *> COBOL-2014 there is no debugging indicator of either kind, so
      *> the line is refused for the indicators (COBOL0902).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8412-REMOVED.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
      D    >>D DISPLAY "DEBUG".
           STOP RUN.
