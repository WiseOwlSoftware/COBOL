      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L2_5-2
      *> rules: [2014-GR-9.3.6-L2.5]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL2.5 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r8 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6D
           CLASS S6E
           CLASS S6G
           CLASS S6K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE S6D.
       01 E USAGE OBJECT REFERENCE S6E.
       01 G USAGE OBJECT REFERENCE S6G.
       01 K USAGE OBJECT REFERENCE S6K.
       01 U USAGE OBJECT REFERENCE.
       01 W2 PIC 9(2) VALUE 7.
       01 W3 PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S6D "NEW" RETURNING D.
           INVOKE D "M".
           INVOKE D "N" USING BY VALUE W3.
           INVOKE D "N" USING BY VALUE W2.
           INVOKE D "N" USING BY VALUE 1234.
           SET U TO D.
           INVOKE U "M".
           INVOKE S6E "NEW" RETURNING E.
           INVOKE E "M".
           INVOKE E "N" USING BY VALUE W3.
           INVOKE E "N" USING BY VALUE W2.
           INVOKE E "N" USING BY VALUE 1234.
           SET U TO E.
           INVOKE U "M".
           INVOKE S6G "NEW" RETURNING G.
           INVOKE G "M".
           INVOKE G "N" USING BY VALUE W3.
           INVOKE G "N" USING BY VALUE W2.
           INVOKE G "N" USING BY VALUE 1234.
           SET U TO G.
           INVOKE U "M".
           INVOKE S6K "NEW" RETURNING K.
           INVOKE K "M".
           INVOKE K "N" USING BY VALUE W3.
           INVOKE K "N" USING BY VALUE W2.
           INVOKE K "N" USING BY VALUE 1234.
           SET U TO K.
           INVOKE U "M".
           STOP RUN.
       END PROGRAM S6P1.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A-M".
       END METHOD M.
       METHOD-ID. N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "A-N".
       END METHOD N.
       END OBJECT.
       END CLASS S6A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6B INHERITS FROM S6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6B.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6C INHERITS FROM S6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
       END METHOD M.
       METHOD-ID. N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "C-N".
       END METHOD N.
       END OBJECT.
       END CLASS S6C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6D INHERITS FROM S6B S6C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6B
           CLASS S6C.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6D.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6E INHERITS FROM S6C S6B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6C
           CLASS S6B.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6E.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6G INHERITS FROM S6D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6D.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6G.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6H INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "H-M".
       END METHOD M.
       METHOD-ID. N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "H-N".
       END METHOD N.
       END OBJECT.
       END CLASS S6H.
       IDENTIFICATION DIVISION.
       CLASS-ID. S6K INHERITS FROM S6B S6H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S6B
           CLASS S6H.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS S6K.
