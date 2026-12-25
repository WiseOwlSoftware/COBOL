      *>--- conformance-case
      *> id: FMT-8_4_3_9_2
      *> rules: [FMT-8.4.3.9.2, FMT-8.4.3.1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.2 (Object property). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Cnt PIC 9(3) VALUE 7 PROPERTY.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Counter.
       01 wsv PIC 9(3).
       01  WSV-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING obj
           MOVE Cnt OF obj TO wsv
           MOVE WSV TO WSV-E
           DISPLAY WSV-E
           MOVE 42 TO Cnt OF obj
           MOVE Cnt OF obj TO wsv
           MOVE WSV TO WSV-E
           DISPLAY WSV-E
           STOP RUN.
       END PROGRAM Main.
