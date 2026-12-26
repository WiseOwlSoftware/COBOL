      *>--- conformance-case
      *> id: unstring-count-in-without-delimited-85
      *> rules: [1985-SR-VI.6.27.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: unstring-operands-refusal-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR6: "The DELIMITER IN phrase and the COUNT IN
      *> phrase may be specified only if the DELIMITED BY phrase is
      *> specified." The marked statement breaks it: COUNT IN stands
      *> without DELIMITED BY, on the second receiving item. Fails if
      *> only the first receiving item is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5UN21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(12) VALUE "AB,CD;EF".
       01 D1 PIC X VALUE ",".
       01 D2 PIC X VALUE ";".
       01 R1 PIC X(5).
       01 R2 PIC X(5).
       01 DI PIC X.
       01 CI PIC 99.
       01 TA PIC 99 VALUE 0.
       01 PX PIC 99 VALUE 1.
       01 AL PIC A(12) VALUE "ABCD".
       01 ND PIC 9 VALUE 1.
       01 NS PIC 9(12) VALUE 1.
       01 ED PIC ZZ9.
       01 RC PIC 9(5) COMPUTATIONAL.
       01 RP PIC 9(3)P.
       01 NI PIC 9V9.
       01 KP PIC 9P.
       01 TP PIC 9P VALUE 0.
       01 TI PIC 9V9 VALUE 0.
       01 PP PIC 9P VALUE 0.
       01 PI PIC 9V9 VALUE 1.
       01 PS PIC 9 VALUE 1.
       01 PG.
          05 PG1 PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING
               SRC
               INTO
               R1
<<             R2
                   COUNT IN CI
               WITH POINTER PX
               TALLYING IN TA
           END-UNSTRING.
           DISPLAY "OK".
           STOP RUN.
