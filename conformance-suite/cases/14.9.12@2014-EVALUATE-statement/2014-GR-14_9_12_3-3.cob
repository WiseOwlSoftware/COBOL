      *>--- conformance-case
      *> id: 2014-GR-14_9_12_3-3
      *> rules: [2014-GR-14.9.12.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.12.3 GR3 (EVALUATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CHG52.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 A-IN PIC 9.
       01 R-OUT PIC 9.
       PROCEDURE DIVISION USING A-IN RETURNING R-OUT.
           MOVE A-IN TO XV
           MOVE 9 TO R-OUT
           GOBACK.
       END FUNCTION CHG52.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EV3S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CHG52.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XV PIC 9 EXTERNAL.
       01 T VALUE "12345".
          05 E PIC 9 OCCURS 5 TIMES.
       01 B1 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-P.
      *> GR3: the subject gets its value at the beginning, so the
      *> function in the first WHEN, which moves 4 to XV, does not
      *> change it. A compiler that reads XV again shows A-NEW.
           MOVE 1 TO XV
           EVALUATE XV
               WHEN CHG52 (4) DISPLAY "A-9"
               WHEN 4 DISPLAY "A-NEW"
               WHEN 1 DISPLAY "A-OLD"
               WHEN OTHER DISPLAY "A-OTHER"
           END-EVALUATE
      *> The same for the subscript of the subject.
           MOVE 1 TO XV
           EVALUATE E (XV)
               WHEN CHG52 (4) DISPLAY "S-9"
               WHEN 4 DISPLAY "S-NEW"
               WHEN 1 DISPLAY "S-OLD"
               WHEN OTHER DISPLAY "S-OTHER"
           END-EVALUATE
      *> The same for the truth value of a condition (GR3 e).
           MOVE 1 TO XV
           EVALUATE TRUE ALSO XV = 1
               WHEN CHG52 (4) = 0 ALSO ANY DISPLAY "C-0"
               WHEN XV = 4 ALSO TRUE DISPLAY "C-OLD"
               WHEN OTHER DISPLAY "C-NEW"
           END-EVALUATE
      *> GR3 a): a one-position boolean item is identifier-1, so it
      *> takes a class condition, whose subject is identifier-1.
           EVALUATE B1
               WHEN IS BOOLEAN DISPLAY "B-CLASS=Y"
               WHEN OTHER DISPLAY "B-CLASS=N"
           END-EVALUATE
           STOP RUN.
       END PROGRAM EV3S.
