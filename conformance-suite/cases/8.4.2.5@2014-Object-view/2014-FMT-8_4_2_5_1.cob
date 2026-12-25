      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_5_1
      *> rules: [2014-FMT-8.4.2.5.1, 2002-FMT-8.4.2.5.1, FMT-8.4.3.5.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.5.1, the same in §2002:8.4.2.5.1 and
      *> §2023:8.4.3.5.2: the general format of the object view does not
      *> underline the word OF of FACTORY OF, so it may be left out. U
      *> refers to the factory object of FVC; the view gives it to F, and
      *> the factory method SAY runs.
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
