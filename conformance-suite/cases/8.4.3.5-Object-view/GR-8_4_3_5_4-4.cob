      *>--- conformance-case
      *> id: GR-8_4_3_5_4-4
      *> rules: [GR-8.4.3.5.4-4, SR-8.10-T3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR4 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.5.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R.
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE.
       01 Y USAGE OBJECT REFERENCE C ONLY.
       01 N PIC 9(3).
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE C "NEW" RETURNING X.
           SET Y TO X AS C ONLY.
           INVOKE Y "GETV" RETURNING N.
           MOVE N TO N-E
           DISPLAY N-E.
           IF Y = X
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF.
           STOP RUN.
       END PROGRAM MAIN.
