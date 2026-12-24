      *>--- conformance-case
      *> id: 2002-GR-9_3_13-p2
      *> rules: [2002-GR-9.3.13-p2, 2014-GR-9.3.13-p1,
      *>    2014-GR-9.3.13-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:9.3.13 p2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Elem.
       PROCEDURE DIVISION.
       END INTERFACE Elem.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Holder USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       PROCEDURE DIVISION.
       METHOD-ID. GetIt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GetIt.
       END INTERFACE Holder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE Elem
           INTERFACE Holder
           INTERFACE ElemHolder EXPANDS Holder USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE OBJECT REFERENCE ElemHolder.
       PROCEDURE DIVISION.
           SET H TO NULL
           IF H = NULL
               DISPLAY "EXPANDED"
           END-IF
           STOP RUN.
       END PROGRAM Main.
