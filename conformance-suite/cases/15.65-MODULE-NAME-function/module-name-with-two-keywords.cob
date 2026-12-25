      *>--- conformance-case
      *> id: module-name-with-two-keywords
      *> rules: [FMT-15.65.2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: FMT-15_65_2
      *> source-format: fixed
      *>---
      *> The general format of the MODULE-NAME function (§2023:15.65.2):
      *> between the parentheses a brace holds the five keywords, so one
      *> of them is written. Here two are.
      *> Fails if a list of keywords is taken and one of them used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MNFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(256).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (ACTIVATING) TO WS-NAME
           DISPLAY "ACTIVATING ACCEPTED"
<<         MOVE FUNCTION MODULE-NAME (CURRENT TOP-LEVEL)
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
