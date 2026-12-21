*>--- conformance-case
*> id: pb7521_checking_off_by_name_2002
*> rules: [2002-GR-14.8.22.3-7]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7521 at COBOL-2002 - a method is bound by its name alone: "if a method with the method-name
      *> specified in the invocation is defined in the class of the object, that method is bound" (cite.py --check
      *> "§2002:9.3.5 GRL2.1" -> OK). With --conformance-checking off the nonconforming activations below compile and
      *> the method runs; the standard states no result for them, and WiseOwl's determination is the MOVE
      *> (docs/conformance D-NONCONFORMING-ACTIVATION). Both crashed the compiler (UnbuiltPlaceException).
      *> DERIVATION:
      *>   NUM  PIC X(4) "0042" BY CONTENT into PIC 9(4): the MOVE's unsigned integer 0042   -> NUM:0042
      *>   RD9  returns PIC 9V99 1.25 into PIC X(4): no MOVE admits it, so the converter
      *>        transfers the sender's digit characters, left-justified                    -> RX=125
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7521B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7521B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE C7521B.
       01 X4  PIC X(4) VALUE "0042".
       01 RX  PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
           INVOKE C7521B "NEW" RETURNING OBJ
           INVOKE OBJ "NUM" USING BY CONTENT X4
           INVOKE OBJ "RD9" RETURNING RX
           DISPLAY "RX=" RX
           STOP RUN.
       END PROGRAM P7521B.

       IDENTIFICATION DIVISION.
       CLASS-ID. C7521B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NUM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "NUM:" L.
       END METHOD NUM.
       METHOD-ID. RD9.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9V99.
       PROCEDURE DIVISION RETURNING L.
           MOVE 1.25 TO L.
       END METHOD RD9.
       END OBJECT.
       END CLASS C7521B.
