      *>--- conformance-case
      *> id: repository_details_of_a_function_ignored
      *> rules: [GR-12.3.8.4-11, 2014-GR-12.3.7.3-11,
      *>    2002-GR-12.2.7.3-11]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> files: [RDIFA.cbl, RDIFBT.cbl]
      *> compilations: ["RDIFA.cbl update", "RDIFBT.cbl update",
      *>    "{self}"]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR11 a) (§2014:12.3.7.3 GR11 and
      *> §2002:12.2.7.3 GR11 the same): for a function definition
      *> "specified previously in the same compilation group, the
      *> details are taken from that function definition, which is the
      *> function that will be activated, and the details in the
      *> external repository are ignored"; b) for a function prototype
      *> definition of the group "the details are taken from that
      *> function prototype definition and the details in the external
      *> repository are ignored".
      *> The external repository has the definition of RDIFA, PIC 9(4)
      *> to PIC 9(4), and the prototype of RDIFB, which has two
      *> parameters. In this group both have one parameter and a
      *> returning item PIC X(8). RDIFA is defined before the caller
      *> RDIFC and gives its argument reversed. RDIFB has its
      *> prototype first and its definition after the caller, and
      *> gives its argument in upper case.
      *> Fails if the details of the external repository come first:
      *> the references are refused for their arguments, or the
      *> function of the repository is activated.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RDIFB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  S PIC X(8).
       01  R PIC X(8).
       PROCEDURE DIVISION USING S RETURNING R.
       END FUNCTION RDIFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIFM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RDIFC"
           STOP RUN.
       END PROGRAM RDIFM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RDIFA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  S PIC X(8).
       01  R PIC X(8).
       PROCEDURE DIVISION USING S RETURNING R.
       MAIN-P.
           MOVE FUNCTION REVERSE (S) TO R
           GOBACK.
       END FUNCTION RDIFA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDIFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RDIFA
           FUNCTION RDIFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(8) VALUE "abcdefgh".
       01  W PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION RDIFA (T) TO W
           DISPLAY "DEFINITION " W
           MOVE FUNCTION RDIFB (T) TO W
           DISPLAY "PROTOTYPE " W
           GOBACK.
       END PROGRAM RDIFC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RDIFB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  S PIC X(8).
       01  R PIC X(8).
       PROCEDURE DIVISION USING S RETURNING R.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE (S) TO R
           GOBACK.
       END FUNCTION RDIFB.
