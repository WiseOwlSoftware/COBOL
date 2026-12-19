      *>--- conformance-case
      *> id: 2002-GR-9_3_2-p1
      *> rules: [2002-GR-9.3.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.2 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Inline method
      *> invocation (class-name :: literal) yields an implicitly-defined
      *> object reference; USAGE OBJECT REFERENCE items are explicit;
      *> the operator '::' takes separator spaces; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJREF1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OR-A USAGE OBJECT REFERENCE.
       01 OR-B USAGE OBJECT REFERENCE.
       01 OR-C USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE BASE "NEW" RETURNING OR-A
           SET OR-B TO OR-A
           SET OR-C TO BASE :: "NEW"
           IF OR-A = OR-B
               DISPLAY "SAME OBJECT"
           ELSE
               DISPLAY "NOT SAME"
           END-IF
           IF OR-A = OR-C
               DISPLAY "NOT DISTINCT"
           ELSE
               DISPLAY "DISTINCT OBJECTS"
           END-IF
           STOP RUN.
