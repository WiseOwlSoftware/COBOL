      *>--- conformance-case
      *> id: pb8103-evaluate-range-class-list
      *> rules: [SR-14.9.13.3-4, 2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2002:14.8.12.2 SR4 and 2014:14.9.12.2 SR4: "The two operands in a
      *> range-expression shall be of the same class and shall not be of
      *> class boolean, object or pointer." Class message-tag is
      *> COBOL-2023's, so the message at 2002 and 2014 names three
      *> classes (kb/Work PB8103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8103T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE P
               WHEN P THRU Q DISPLAY "Y"
               WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
