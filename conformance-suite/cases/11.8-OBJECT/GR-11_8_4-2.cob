      *>--- conformance-case
      *> id: GR-11_8_4-2
      *> rules: [GR-11.8.4-2, GR-9.3.7-p1, GR-9.3.8.2.1-p1,
      *>    GR-9.3.8.2.2-p1, 2014-GR-11.8.3-2, 2014-GR-9.3.7-p1,
      *>    2014-GR-9.3.8.1-p1, 2014-GR-9.3.8.1.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.8.4 GR2 (OBJECT paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.8.4 GR2c) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Intf1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE Intf1.

       IDENTIFICATION DIVISION.
       CLASS-ID. Parent INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE Intf1.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS Intf1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PARENT GREET".
       END METHOD GREET.
       END OBJECT.
       END CLASS Parent.

       IDENTIFICATION DIVISION.
       CLASS-ID. Child INHERITS FROM Parent.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Parent.
       END CLASS Child.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Child
           INTERFACE Intf1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REF-1 USAGE OBJECT REFERENCE Intf1.
       PROCEDURE DIVISION.
           INVOKE Child "NEW" RETURNING REF-1
           INVOKE REF-1 "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM Main.
