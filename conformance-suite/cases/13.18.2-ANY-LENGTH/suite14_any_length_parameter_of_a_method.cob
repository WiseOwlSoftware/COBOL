      *>--- conformance-case
      *> id: suite14_any_length_parameter_of_a_method
      *> rules: [GR-13.18.2.4-1, 2014-GR-13.18.2.3-1,
      *>    2002-GR-13.16.2.3-1, GR-14.8.2.3.2-L2.2,
      *>    2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 rule 2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1):
      *> "If the formal parameter is described with the ANY LENGTH
      *> clause, its length is considered to match the length of the
      *> corresponding argument." The activated element is a method and
      *> the arguments, passed by reference, have five characters and
      *> two. §2023:13.18.2.4 GR1 b) (§2014:13.18.2.3 GR1,
      *> §2002:13.16.2.3 GR1): the parameter is treated "as though
      *> there were n repetitions of the picture symbol", where n is
      *> the length of the argument. Fails if the parameter has one
      *> character, or if its PICTURE clause has to be that of the
      *> argument.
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
