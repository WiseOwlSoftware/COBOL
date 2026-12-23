      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_5_1
      *> rules: [2014-FMT-8.4.2.5.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.5.1 (Object-view). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACNOOF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 F USAGE OBJECT REFERENCE FACTORY OF FVC.
       PROCEDURE DIVISION.
           SET U TO FVC
           SET F TO U AS FACTORY FVC
           INVOKE F "SAY"
           STOP RUN.
       END PROGRAM FACNOOF.
       IDENTIFICATION DIVISION.
       CLASS-ID. FVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY".
       END METHOD SAY.
       END FACTORY.
       END CLASS FVC.
