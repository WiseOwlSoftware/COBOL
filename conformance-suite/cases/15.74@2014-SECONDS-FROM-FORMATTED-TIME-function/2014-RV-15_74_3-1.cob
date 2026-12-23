      *>--- conformance-case
      *> id: 2014-RV-15_74_3-1
      *> rules: [2014-RV-15.74.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.74.3 RV1 (SECONDS-FROM-FORMATTED-TIME function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.74.3 RV1: (H * 3600) + (M * 60) + S, H, M and S
      *> taken from the hours, minutes and seconds subfields of the
      *> format, in a time format or a combined format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SF5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(5)V99.
       01 E PIC ZZZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "YYYY-MM-DDThh:mm:ss" "2023-01-31T01:02:03").
           PERFORM P.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "YYYYDDDThhmmss+hhmm" "2023365T235958+0530").
           PERFORM P.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "YYYY-Www-DThh:mm:ss.ssZ" "2023-W05-3T10:20:30.45Z").
           PERFORM P.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               "hhmmss.ss" "00000050").
           PERFORM P.
           STOP RUN.
       P.
           MOVE R TO E.
           DISPLAY E.
