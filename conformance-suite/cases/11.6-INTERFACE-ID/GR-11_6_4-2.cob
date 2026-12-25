      *>--- conformance-case
      *> id: GR-11_6_4-2
      *> rules: [GR-11.6.4-2, GR-8.3.2.2.12-p1, GR-9.3.8.2.2-p2,
      *>    GR-9.3.10-p1, GR-10.2-p1, GR-10.2-p2, GR-11.6.1-p1,
      *>    SR-8.4.6.4-p3, SR-8.4.6.4-p4, GR-11.6.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.6.4 GR2 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.6.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2 INHERITS FROM I1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1
           INTERFACE I2.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "M1 VIA I2".
       END METHOD M1.
       END OBJECT.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I2.
       PROCEDURE DIVISION.
           INVOKE C "New" RETURNING OBJ
           INVOKE OBJ "M1"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
