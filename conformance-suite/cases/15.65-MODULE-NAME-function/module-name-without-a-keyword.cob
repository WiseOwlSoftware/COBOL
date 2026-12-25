      *>--- conformance-case
      *> id: module-name-without-a-keyword
      *> rules: [FMT-15.65.2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: FMT-15_65_2
      *> source-format: fixed
      *>---
      *> The general format of the MODULE-NAME function (§2023:15.65.2):
      *> after MODULE-NAME come the parentheses with one of five keywords,
      *> and no bracket makes them optional. Here they are left out.
      *> Fails if a keyword, such as CURRENT, is assumed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(256).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (ACTIVATING) TO WS-NAME
           DISPLAY "ACTIVATING ACCEPTED"
<<         MOVE FUNCTION MODULE-NAME
               TO WS-NAME
           DISPLAY "CURRENT ACCEPTED"
           CALL "MNINNER"
           MOVE FUNCTION MODULE-NAME (STACK) TO WS-NAME
           DISPLAY "STACK ACCEPTED"
           MOVE FUNCTION MODULE-NAME (TOP-LEVEL) TO WS-NAME
           DISPLAY "TOP-LEVEL ACCEPTED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNINNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NEST PIC X(256).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (NESTED) TO WS-NEST
           DISPLAY "NESTED ACCEPTED"
           GOBACK.
       END PROGRAM MNINNER.
       END PROGRAM MNFMT.
