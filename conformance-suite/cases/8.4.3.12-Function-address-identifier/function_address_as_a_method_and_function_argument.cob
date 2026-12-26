      *>--- conformance-case
      *> id: function_address_as_a_method_and_function_argument
      *> rules: [GR-8.4.3.12.4-1, 2014-GR-8.4.2.12.3-1,
      *>    GR-8.4.3.12.4-3, 2014-GR-8.4.2.12.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.12.4 GR1 and GR3 (§2014:8.4.2.12.3 GR1 and GR3): a
      *> function-address-identifier is a function-pointer restricted
      *> to the prototype it names, so it is an argument of a method
      *> and of a function, BY CONTENT, BY REFERENCE and through a
      *> universal object reference. FADDRA returns 7 and FADDRB 9.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0007" TO R
           GOBACK.
       END FUNCTION FADDRA.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "0009" TO R
           GOBACK.
       END FUNCTION FADDRB.

       IDENTIFICATION DIVISION.
       CLASS-ID. FADDRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  N PIC X(4).
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO FADDRA.
       PROCEDURE DIVISION USING L-FP.
           MOVE FUNCTION L-FP () TO N
           DISPLAY N
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS FADDRC.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FADDRU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FADDRA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-FP USAGE FUNCTION-POINTER TO FADDRA.
       01  R PIC X(4).
       PROCEDURE DIVISION USING L-FP RETURNING R.
           MOVE FUNCTION L-FP () TO R
           GOBACK.
       END FUNCTION FADDRU.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. FADDRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FADDRC
           FUNCTION FADDRA
           FUNCTION FADDRB
           FUNCTION FADDRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WN PIC X(8) VALUE "FADDRB".
       01  W PIC X(4).
       01  O USAGE OBJECT REFERENCE.
       01  FP USAGE FUNCTION-POINTER TO FADDRA.
       PROCEDURE DIVISION.
           INVOKE FADDRC "M1" USING BY CONTENT
               ADDRESS OF FUNCTION FADDRB
           INVOKE FADDRC "M1" USING BY CONTENT ADDRESS OF FUNCTION WN
           INVOKE FADDRC "M1" USING BY REFERENCE
               ADDRESS OF FUNCTION FADDRA
           SET O TO FADDRC
           SET FP TO ADDRESS OF FUNCTION FADDRB
           INVOKE O "M1" USING FP
           INVOKE O "M1" USING ADDRESS OF FUNCTION FADDRA
           MOVE FUNCTION FADDRU (ADDRESS OF FUNCTION FADDRB) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM FADDRM.
