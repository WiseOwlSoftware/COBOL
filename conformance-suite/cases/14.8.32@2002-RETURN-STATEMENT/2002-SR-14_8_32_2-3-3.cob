      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-3-3
      *> rules: [2002-SR-14.8.32.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR3 b): the INTO phrase may be specified "If
      *> all record-names associated with file-name-1 and the data
      *> item referenced by identifier-1 describe an alphanumeric
      *> group item or an elementary item of category alphanumeric or
      *> category national." A file with one record description is
      *> allowed by a) whatever its category (2002-SR-14_8_32_2-3-2),
      *> so SW has two, both elementary and of category national, as
      *> is the item. The national program collating sequence, D C B
      *> A, is the order of the records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETNAT2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "retnat2.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-N PIC N(3).
       01 SW-M PIC N(3).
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
           MOVE N"DDD" TO SW-M
           RELEASE SW-M.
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
