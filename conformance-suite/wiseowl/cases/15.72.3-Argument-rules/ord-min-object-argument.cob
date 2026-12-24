*>--- conformance-case
*> id: ord-min-object-argument
*> rules: [AR-15.72.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.72.3 AR1: "Argument-1 shall not be of class boolean, message-tag, object, or pointer". OB is of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJARGORDMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           IF FUNCTION ORD-MIN(OB OB) = 1 DISPLAY "ACCEPTED" END-IF
           STOP RUN.
