      *>--- conformance-case
      *> id: record_of_a_sort_file_is_internal
      *> rules: [GR-8.6.3-p4, 2014-GR-8.6.2-p4, 2002-GR-8.6.2-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.3, §2014:8.6.2, §2002:8.6.2: the records of a
      *> sort-merge file description entry and their data items are
      *> always internal.
      *> Two programs describe a sort file SW with a record SR. The
      *> input procedure of the first puts AAA in its SR and calls
      *> the second, which puts BBB in its own SR. The record that is
      *> released, sorted and returned is the first program's, so it
      *> holds AAA.
      *> Fails if the two descriptions name one record: BBB is
      *> sorted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDINT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sdint.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SR-A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SR-A
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "AAA" TO SR-A
           CALL "SDINT2"
           DISPLAY "BEFORE RELEASE " SR-A
           RELEASE SR.
       OUT-S SECTION.
       OUT-P.
           RETURN SW AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RETURNED " SR-A
           END-RETURN
           RETURN SW AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " SR-A
           END-RETURN.
       END PROGRAM SDINT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDINT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sdint.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SR-A PIC X(3).
       PROCEDURE DIVISION.
       P2.
           MOVE "BBB" TO SR-A
           DISPLAY "SECOND " SR-A
           GOBACK.
       END PROGRAM SDINT2.
