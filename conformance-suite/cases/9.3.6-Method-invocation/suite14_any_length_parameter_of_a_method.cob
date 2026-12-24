      *>--- conformance-case
      *> id: suite14_any_length_parameter_of_a_method
      *> rules: [GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3, 2002-GR-9.3.7.1.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.2.3 GR1: "None"
      *> A PIC X ANY LENGTH parameter takes an alphanumeric argument by
      *> reference and has its length.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1B7UNWIK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. LEN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC Z9.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           COMPUTE N = FUNCTION LENGTH(L)
           DISPLAY N " " L.
       END METHOD LEN.
       END OBJECT.
       END CLASS W1B7UNWIK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1B7UNWI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1B7UNWIK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1B7UNWIK.
       01 X5 PIC X(5) VALUE "FIVE5".
       01 X2 PIC XX VALUE "TW".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1B7UNWIK "NEW" RETURNING O
           INVOKE O "LEN" USING X5
           INVOKE O "LEN" USING X2
           STOP RUN.
       END PROGRAM W1B7UNWI.
