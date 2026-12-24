      *>--- conformance-case
      *> id: suite14_content_argument_reference_parameter
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.4: "is specified with the BY REFERENCE phrase"
      *> A content argument opposite a parameter passed by reference.
      *> The control of the case with a value parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. WMV141VK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LE PIC Z9.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION USING BY REFERENCE L.
           MOVE L TO LE
           DISPLAY LE.
       END METHOD M.
       END OBJECT.
       END CLASS WMV141VK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WMV141V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WMV141VK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WMV141VK.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WMV141VK "NEW" RETURNING O
           INVOKE O "M" USING BY CONTENT N
           STOP RUN.
       END PROGRAM WMV141V.
