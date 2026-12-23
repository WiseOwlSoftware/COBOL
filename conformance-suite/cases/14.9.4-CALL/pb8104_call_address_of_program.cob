      *>--- conformance-case
      *> id: pb8104_call_address_of_program
      *> rules: [SR-14.9.4.3-1, GR-8.4.3.13.4-1,
      *>     2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> "Identifier-1 shall be defined as an alphanumeric, national, or
      *> program-pointer data item" (2002:14.8.4.2 SR1, 2014:14.9.4.2
      *> SR1, 2023:14.9.4.3 SR1). A program-address-identifier is an
      *> identifier (format 9) that "creates a unique data item of class
      *> pointer and category program-pointer" (2002:8.4.2.12.3 GR1,
      *> 2014:8.4.2.13.3 GR1, 2023:8.4.3.13.4 GR1), so CALL takes it, over
      *> a literal and over identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(8) VALUE "PB8104I".
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL ADDRESS OF PROGRAM "PB8104I" USING X
           END-CALL
           MOVE "DEF" TO X
           CALL ADDRESS OF PROGRAM WS-NAME USING X
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           STOP RUN.
       END PROGRAM PB8104H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8104I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(3).
       PROCEDURE DIVISION USING LR.
       SUB-PARA.
           DISPLAY "SUB " LR
           GOBACK.
       END PROGRAM PB8104I.
