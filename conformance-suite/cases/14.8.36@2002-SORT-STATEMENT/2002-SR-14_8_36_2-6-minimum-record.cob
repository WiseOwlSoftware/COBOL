      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-6-minimum-record
      *> rules: [2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR6 g): when file-name-1 has variable-length
      *> records, the key data items shall be contained in the first n bytes,
      *> n the minimum record size of the file. SW's RECORD clause states 2
      *> to 4 bytes and the key SK is bytes 3 and 4, so WiseOwl refuses the
      *> SORT with COBOL0874. 2002-SR-14_8_36_2-6-legal is the accepted
      *> counterpart of the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6S6G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "s6gw.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 4 CHARACTERS.
       01 SA PIC XX.
       01 SB.
          05 FILLER PIC XX.
          05 SK PIC XX.
       PROCEDURE DIVISION.
       M1. SORT SW ASCENDING KEY SK INPUT PROCEDURE IN-P
               OUTPUT PROCEDURE OUT-P.
           STOP RUN.
       IN-P.
           MOVE "AA" TO SA.
           RELEASE SA.
       OUT-P.
           RETURN SW AT END CONTINUE END-RETURN.
