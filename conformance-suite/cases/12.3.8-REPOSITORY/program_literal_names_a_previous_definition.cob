      *>--- conformance-case
      *> id: program_literal_names_a_previous_definition
      *> rules: [GR-12.3.8.4-10, 2014-GR-12.3.7.3-10,
      *>    2002-GR-12.2.7.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR10 a) (§2014:12.3.7.3 GR10, §2002:12.2.7.3
      *> GR10): "if the externalized name of the program prototype is
      *> the externalized name of a program definition specified
      *> previously in the same compilation group, the details are
      *> taken from that program definition, which is the program that
      *> will be called". NOTE 1: "Literal-3, if specified, is the
      *> externalized name of the program prototype".
      *> The specifier is PROGRAM REPLITW AS "REPLITX". The definition
      *> with the externalized name REPLITX is REPLITD, which adds 1;
      *> another definition has the name REPLITW and adds 5. Both come
      *> before the caller, and neither has a prototype. 10 becomes 11.
      *> Fails if the word of the specifier is looked for among the
      *> previous definitions in place of the literal: 15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLITB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "REPLITM"
           STOP RUN.
       END PROGRAM REPLITB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLITD AS "REPLITX".
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 99.
       PROCEDURE DIVISION USING P.
       SUB-P.
           ADD 1 TO P
           GOBACK.
       END PROGRAM REPLITD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLITW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 99.
       PROCEDURE DIVISION USING P.
       SUB-P.
           ADD 5 TO P
           GOBACK.
       END PROGRAM REPLITW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLITM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM REPLITW AS "REPLITX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL REPLITW USING N
           EVALUATE N
               WHEN 11    DISPLAY "THE PROGRAM OF THE LITERAL"
               WHEN 15    DISPLAY "THE PROGRAM OF THE WORD"
               WHEN OTHER DISPLAY "NEITHER"
           END-EVALUATE
           GOBACK.
       END PROGRAM REPLITM.
