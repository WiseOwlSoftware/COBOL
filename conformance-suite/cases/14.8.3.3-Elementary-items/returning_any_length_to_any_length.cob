      *>--- conformance-case
      *> id: returning_any_length_to_any_length
      *> rules: [2002-SR-14.7.2.2-L3.4, 2014-SR-14.8.2.2-L3.4,
      *>    GR-14.8.3.3-L3.4, GR-14.8.3.3-L3.5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2): "If the receiving
      *> operand is described with the ANY LENGTH clause, the sending
      *> operand shall also be described with the ANY LENGTH clause." Both
      *> are. "The length of the sending operand is considered to match the
      *> length of the receiving operand", 3 characters here, so the value
      *> DEFG is cut to DEF and replaces ABC.
      *> A compiler that refuses every ANY LENGTH item as the receiving
      *> operand does not translate the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26ALN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26ALNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "A26ALNC" AS NESTED USING A1
           DISPLAY A1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26ALNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE A26ALNK.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
       C-P.
           INVOKE A26ALNK "NEW" RETURNING O
           INVOKE O "GETC" RETURNING AL
           GOBACK.
       END PROGRAM A26ALNC.
       END PROGRAM A26ALN.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26ALNK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE "DEFG" TO R.
       END METHOD GETC.
       END OBJECT.
       END CLASS A26ALNK.
