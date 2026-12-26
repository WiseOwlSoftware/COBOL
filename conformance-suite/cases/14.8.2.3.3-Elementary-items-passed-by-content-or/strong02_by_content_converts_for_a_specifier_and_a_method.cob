      *>--- conformance-case
      *> id: strong02_by_content_converts_for_a_specifier_and_a_method
      *> rules: [GR-14.8.2.3.3-L2.2, 2002-SR-14.7.1.2.2-L2.2, 2002-FMT-10.5.1,
      *>    GR-14.8.2.3.3-L2.1, 2002-GR-14.1.3-9, 2014-GR-14.2.3-9,
      *>    2014-SR-14.8.1.2.2-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (§2014:14.8.1.2.2 and §2002:14.7.1.2.2 have
      *> the rule too): "If the formal parameter is numeric, the
      *> conformance rules are the same as for a COMPUTE statement with
      *> the argument as the sending operand", and otherwise "the
      *> conformance rules are the same as for a MOVE statement". The
      *> activated element is a program for which there is a
      *> program-specifier in the REPOSITORY paragraph, and then a
      *> method. The argument 2.7 is stored in the numeric parameter of
      *> four digits as 2, and the five characters ABCDE are cut to the
      *> two of the alphanumeric one.
      *> Fails if the argument is refused, or if the parameter sees the
      *> characters of the argument: 27, and not 2.
       PROGRAM-ID. S02CNVP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       01 T PIC X(2).
       PROCEDURE DIVISION USING L T.
       END PROGRAM S02CNVP.
       PROGRAM-ID. S02CNVM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S02CNVP
           CLASS S02CNVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9V9 VALUE 2.7.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL S02CNVP USING BY CONTENT V BY CONTENT W
           INVOKE S02CNVC "TAKE" USING BY CONTENT V BY CONTENT W
           STOP RUN.
       END PROGRAM S02CNVM.
       PROGRAM-ID. S02CNVP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       01 T PIC X(2).
       PROCEDURE DIVISION USING L T.
       P1.
           MOVE L TO E
           DISPLAY "PROGRAM [" E "] [" T "]"
           GOBACK.
       END PROGRAM S02CNVP.
       CLASS-ID. S02CNVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       01 T PIC X(2).
       PROCEDURE DIVISION USING L T.
       P1.
           MOVE L TO E
           DISPLAY "METHOD [" E "] [" T "]".
       END METHOD TAKE.
       END FACTORY.
       END CLASS S02CNVC.
