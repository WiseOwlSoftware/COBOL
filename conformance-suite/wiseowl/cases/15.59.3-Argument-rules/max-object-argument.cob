*>--- conformance-case
*> id: max-object-argument
*> rules: [AR-15.59.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.59.3 AR1: "Argument-1 shall not be of class boolean, message-tag, object, or pointer". OB is of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJARGMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION MAX(OB OB)
           STOP RUN.
