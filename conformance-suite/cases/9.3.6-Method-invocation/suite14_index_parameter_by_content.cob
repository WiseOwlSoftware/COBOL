      *>--- conformance-case
      *> id: suite14_index_parameter_by_content
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4, GR-9.3.6-L3.5,
      *>    2014-GR-9.3.6-L3.5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.4: "may be a receiving data item in a SET
      *> statement with the parameter of the invocation as a sending
      *> data item"
      *> An index data item passed by content reaches a parameter of
      *> class index as SET would move it, and NULL and a pointer passed
      *> by value reach a pointer parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. W13W1ZV3K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE-INDEX.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 9 INDEXED BY TI.
       01 N PIC 9.
       01 NE PIC Z9.
       LINKAGE SECTION.
       01 L USAGE INDEX.
       PROCEDURE DIVISION USING L.
           SET TI TO L
           SET N TO TI
           MOVE N TO NE
           DISPLAY "INDEX " NE
           SET L TO TI.
       END METHOD TAKE-INDEX.
       METHOD-ID. TAKE-POINTER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE L.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF.
       END METHOD TAKE-POINTER.
       END OBJECT.
       END CLASS W13W1ZV3K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13W1ZV3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W13W1ZV3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W13W1ZV3K.
       01 UT.
          05 UE PIC X OCCURS 9 INDEXED BY UI.
       01 D USAGE INDEX.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W13W1ZV3K "NEW" RETURNING O
           SET UI TO 7
           SET D TO UI
           INVOKE O "TAKE-INDEX" USING BY CONTENT D
           INVOKE O "TAKE-POINTER" USING BY VALUE NULL
           SET PT TO ADDRESS OF UT
           INVOKE O "TAKE-POINTER" USING BY VALUE PT
           STOP RUN.
       END PROGRAM W13W1ZV3.
