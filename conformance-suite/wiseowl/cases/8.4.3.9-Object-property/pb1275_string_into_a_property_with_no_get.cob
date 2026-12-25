      *>--- conformance-case
      *> id: pb1275_string_into_a_property_with_no_get
      *> rules: [SR-8.4.3.9.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB1275 - the choice D-PROP1 (docs/conformance/3): the
      *> object property that receives the result of a STRING statement
      *> is a receiving item only, so its class needs no GET method,
      *> although the positions that the statement does not reach keep
      *> their content. The text does not say whether they are a sending
      *> use of the property. ABCD and EFGH fill the eight positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS R7KPC
           PROPERTY S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE R7KPC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE R7KPC "NEW" RETURNING A.
           STRING "ABCD" "EFGH" DELIMITED BY SIZE INTO S OF A.
           INVOKE A "SHOWS".
           STOP RUN.
       END PROGRAM R7KPS.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7KPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(8) PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY S.
       END METHOD SHOWS.
       END OBJECT.
       END CLASS R7KPC.
