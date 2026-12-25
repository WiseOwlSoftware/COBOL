      *>--- conformance-case
      *> id: SR-14_9_39_3-12
      *> rules: [SR-14.9.39.3-12, GR-8.8.4.2.15-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR12 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:12.3.8.2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SR12 a) 2: ref-o is described with BASE and the sender ref-b
      *> with its subclass Widget, which the rule allows.
       IDENTIFICATION DIVISION.
       CLASS-ID. Widget INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Ping.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ws-r PIC X(4).
       PROCEDURE DIVISION RETURNING ws-r.
           MOVE "PONG" TO ws-r.
       END METHOD Ping.
       END OBJECT.
       END CLASS Widget.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS Widget.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ref-a USAGE OBJECT REFERENCE Widget.
       01 ref-b USAGE OBJECT REFERENCE Widget.
       01 ref-o USAGE OBJECT REFERENCE BASE.
       01 ws-txt PIC X(4).
       PROCEDURE DIVISION.
           SET ref-a TO NULL.
           IF ref-a = NULL
               DISPLAY "A NULL"
           END-IF.
           INVOKE Widget "NEW" RETURNING ref-b.
           SET ref-a TO ref-b.
           IF ref-a = ref-b
               DISPLAY "SAME"
           END-IF.
           IF ref-a NOT = NULL
               DISPLAY "NOT NULL"
           END-IF.
           INVOKE ref-a "Ping" RETURNING ws-txt.
           DISPLAY ws-txt.
           SET ref-a TO NULL.
           IF ref-a = NULL
               DISPLAY "A NULL AGAIN"
           END-IF.
           SET ref-o TO ref-b.
           IF ref-o = ref-b
               DISPLAY "SUBCLASS"
           END-IF.
           STOP RUN.
       END PROGRAM SETOBJ.
