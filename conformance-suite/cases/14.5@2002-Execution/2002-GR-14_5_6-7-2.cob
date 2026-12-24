      *>--- conformance-case
      *> id: 2002-GR-14_5_6-7-2
      *> rules: [2002-GR-14.5.6-7, 2014-GR-14.6.6-7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR7 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7DRAFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE ES IS "es-ES"
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "nz".
       01 B PIC X(2) VALUE "ñu".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NAMED-ES=" FUNCTION LOCALE-COMPARE(A B ES)
           SET LOCALE LC_COLLATE TO US
           DISPLAY "CURRENT-US=" FUNCTION LOCALE-COMPARE(A B)
           SET LOCALE LC_TIME LC_MONETARY TO ES
           DISPLAY "OTHER-CATS=" FUNCTION LOCALE-COMPARE(A B)
           SET LOCALE LC_COLLATE TO ES
           DISPLAY "CURRENT-ES=" FUNCTION LOCALE-COMPARE(A B)
           STOP RUN.
