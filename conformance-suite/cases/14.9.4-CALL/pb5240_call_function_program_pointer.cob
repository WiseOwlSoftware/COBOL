      *>--- conformance-case
      *> id: pb5240_call_function_program_pointer
      *> rules: [SR-14.9.4.3-1, GR-14.9.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> CALL identifier-1 where identifier-1 is a user-defined
      *> function-identifier whose RETURNING item is USAGE PROGRAM-
      *> POINTER. The result temporary has the returning item's
      *> description and category (§2002:8.4.2.2.3 GR1), so it is the
      *> program-pointer data item §2002:14.8.4.2 SR1 admits, and
      *> §2002:14.8.4.3 GR3 makes the program called the one whose
      *> location it holds. GETP sets its result from the
      *> program-address-identifier ADDRESS OF PROGRAM "PCFPB"
      *> (§2002:8.4.2.12.3 GR1), the location of PCFPB, never a program
      *> named by its image: the call reaches PCFPB once per CALL, and
      *> its WORKING-STORAGE count shows 1 then 2.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PCFPGETP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION RETURNING RP.
           SET RP TO ADDRESS OF PROGRAM "PCFPB".
           GOBACK.
       END FUNCTION PCFPGETP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCFPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PCFPGETP.
       PROCEDURE DIVISION.
           CALL FUNCTION PCFPGETP.
           CALL FUNCTION PCFPGETP.
           DISPLAY "PCFP DONE".
           STOP RUN.
       END PROGRAM PCFPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCFPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-X REDEFINES CNT PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
           DISPLAY "PCFPB CALL " CNT-X.
           GOBACK.
       END PROGRAM PCFPB.
