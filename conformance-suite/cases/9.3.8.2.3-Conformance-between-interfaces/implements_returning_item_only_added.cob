      *>--- conformance-case
      *> id: implements_returning_item_only_added
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR5c2 (§2014:9.3.8.1.2 GR5c2, §2002:9.3.7.1.2
      *> GR5c2): "If the returning item in interface-2 is described
      *> without the ONLY phrase, the returning item in interface-1
      *> shall be described with the same" class-name or a subclass of
      *> it. The prototype returns an object of M28ROX and the method
      *> one of M28ROX ONLY: the class-name is the same, so the class
      *> conforms. Fails if the ONLY phrase is asked for in both or
      *> neither, as it is for a parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28ROX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS M28ROX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. M28ROI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28ROX.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE M28ROX.
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD GETX.
       END INTERFACE M28ROI.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28ROC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS M28ROX
           INTERFACE M28ROI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS M28ROI.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE M28ROX ONLY.
       PROCEDURE DIVISION RETURNING LK-R.
           INVOKE M28ROX "NEW" RETURNING LK-R.
       END METHOD GETX.
       END OBJECT.
       END CLASS M28ROC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28ROM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M28ROX
           CLASS M28ROC
           INTERFACE M28ROI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE M28ROC.
       01 I USAGE OBJECT REFERENCE M28ROI.
       01 X USAGE OBJECT REFERENCE M28ROX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M28ROC "NEW" RETURNING O
           SET I TO O
           INVOKE I "GETX" RETURNING X
           INVOKE X "SPEAK"
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM M28ROM.
