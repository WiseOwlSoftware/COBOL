      *>--- conformance-case
      *> id: GR-9_3_6-L2_5
      *> rules: [GR-9.3.6-L2.5, 2014-GR-9.3.6-L2.5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:9.3.6 GRL2.5 (Objects). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (checked
      *> against the 2023 text, §2023:9.3.6 GRL2.5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SHOW is a method of the class itself and its literal is passed by
      *> value (step 3 without 5c and 5d). SHOWC is a method of the
      *> superclass and its literal is passed by content (step 4 without
      *> 4c and 4d). Each literal is truncated to two digits.
       IDENTIFICATION DIVISION.
       CLASS-ID. LITSUP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  P-E PIC Z9.
       LINKAGE SECTION.
       01 P PIC 99.
       PROCEDURE DIVISION USING P.
           MOVE P TO P-E
           DISPLAY "C=" P-E
           GOBACK.
       END METHOD SHOWC.
       END FACTORY.
       END CLASS LITSUP.
       IDENTIFICATION DIVISION.
       CLASS-ID. LITCLS INHERITS FROM LITSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LITSUP.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  P-E PIC Z9.
       LINKAGE SECTION.
       01 P PIC 99.
       PROCEDURE DIVISION USING BY VALUE P.
           MOVE P TO P-E
           DISPLAY "P=" P-E
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS LITCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS LITCLS.
       PROCEDURE DIVISION.
           INVOKE LITCLS "SHOW" USING BY VALUE 123
           INVOKE LITCLS "SHOWC" USING BY CONTENT 456
           STOP RUN.
       END PROGRAM MAINP.
