      *>--- conformance-case
      *> id: 2002-GR-9_3_2-p2
      *> rules: [2002-GR-9.3.2-p2, 2014-GR-9.3.2-p1, 2014-GR-9.3.2-p2,
      *>    2002-GR-9.3.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.2 p2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Widget INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       END CLASS Widget.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TESTPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Widget.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-A USAGE OBJECT REFERENCE Widget.
       01 OBJ-B USAGE OBJECT REFERENCE Widget.
       PROCEDURE DIVISION.
           INVOKE Widget "New" RETURNING OBJ-A
           INVOKE Widget "New" RETURNING OBJ-B
           IF OBJ-A = OBJ-B
               DISPLAY "SAME"
           ELSE
               DISPLAY "DISTINCT"
           END-IF
           SET OBJ-B TO OBJ-A
           IF OBJ-A = OBJ-B
               DISPLAY "SAME"
           ELSE
               DISPLAY "DISTINCT"
           END-IF
           STOP RUN.
       END PROGRAM TESTPROG.
