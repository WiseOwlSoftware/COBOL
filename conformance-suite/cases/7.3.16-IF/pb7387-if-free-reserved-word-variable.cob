      *>--- conformance-case
      *> id: pb7387-if-free-reserved-word-variable
      *> rules: [GR-7.3.16.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7387 - DEBUGGING is reserved through COBOL-2002 and free
      *> from 2014 (it is in neither the 2014 nor the 2023 list of 8.9), so
      *> there it is a user-defined word, and a compilation-variable-name is
      *> one (8.3.2.2). >>IF DEBUGGING = 1 compares the variable the DEFINE
      *> directive set; it was refused as a malformed expression.
       >>DEFINE DEBUGGING AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7387DV.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF DEBUGGING = 1
           DISPLAY "DEBUG ON"
       >>ELSE
           DISPLAY "DEBUG OFF"
       >>END-IF
       >>EVALUATE DEBUGGING
       >>WHEN 1
           DISPLAY "WHEN 1"
       >>END-EVALUATE
           STOP RUN.
