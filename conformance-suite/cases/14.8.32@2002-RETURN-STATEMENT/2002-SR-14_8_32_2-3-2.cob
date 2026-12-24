      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-3-2
      *> rules: [2002-SR-14.8.32.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR3 b): the INTO phrase may be specified "If
      *> all record-names associated with file-name-1 and the data
      *> item referenced by identifier-1 describe an alphanumeric
      *> group item or an elementary item of category alphanumeric or
      *> category national." The record of SW and the item are of
      *> category national. The national sequence is an alphabet of
      *> literals that puts D before A, so the record DDD is returned
      *> first and AAA second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "retnat.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-N PIC N(3).
       WORKING-STORAGE SECTION.
       01 W-N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-N
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE N"AAA" TO SW-N
           RELEASE SW-N
           MOVE N"DDD" TO SW-N
           RELEASE SW-N.
       OUT-P.
           RETURN SW INTO W-N AT END DISPLAY "AT END" END-RETURN
           IF W-N = N"DDD"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST WRONG"
           END-IF
           RETURN SW INTO W-N AT END DISPLAY "AT END" END-RETURN
           IF W-N = N"AAA"
               DISPLAY "SECOND OK"
           ELSE
               DISPLAY "SECOND WRONG"
           END-IF.
